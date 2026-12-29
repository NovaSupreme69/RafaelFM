//! rafaelfm-bundle: the single-file portable RafaelFM download for Windows.
//!
//! The release workflow embeds the contents of the portable folder as a simple uncompressed payload (see
//! `packaging/windows/make-bundle-payload.ps1`). On first run this program extracts the files into
//! `%LOCALAPPDATA%\RafaelFM\<version>` and starts `RafaelFM.exe` from there, so users only need to download one `.exe`.
//! Nothing is written next to the downloaded file and no PowerShell or installer is needed.

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::path::{Path, PathBuf};
use std::process::{Command, ExitCode};

const VERSION: &str = env!("CARGO_PKG_VERSION");
const PAYLOAD: &[u8] = include_bytes!(concat!(env!("OUT_DIR"), "/payload.bin"));

fn main() -> ExitCode {
    if PAYLOAD.is_empty() {
        error("This RafaelFM bundle does not contain the application files.");
        return ExitCode::FAILURE;
    }

    let Some(base) = bundle_dir() else {
        error("RafaelFM could not find a place to unpack its files (LOCALAPPDATA is not set).");
        return ExitCode::FAILURE;
    };
    let app = base.join("RafaelFM.exe");
    let ready = base.join(".ready");

    if !ready.is_file() || !app.is_file() {
        if let Err(err) = extract(PAYLOAD, &base) {
            error(&format!("RafaelFM could not unpack its files into {}:\n{err}", base.display()));
            return ExitCode::FAILURE;
        }
    }

    match Command::new(&app).args(std::env::args_os().skip(1)).spawn() {
        Ok(child) => {
            #[cfg(windows)]
            {
                // The app's window may come to the foreground: it was the user who started it.
                let _ = unsafe {
                    windows::Win32::UI::WindowsAndMessaging::AllowSetForegroundWindow(child.id())
                };
            }
            #[cfg(not(windows))]
            let _ = child;
            ExitCode::SUCCESS
        }
        Err(err) => {
            error(&format!("RafaelFM could not be started from {}:\n{err}", app.display()));
            ExitCode::FAILURE
        }
    }
}

fn bundle_dir() -> Option<PathBuf> {
    std::env::var_os("LOCALAPPDATA")
        .filter(|value| !value.is_empty())
        .map(PathBuf::from)
        .map(|base| base.join("RafaelFM").join(VERSION))
}

/// Payload format, written by `packaging/windows/make-bundle-payload.ps1`:
/// repeated `[u32 little-endian name length][UTF-8 file name][u64 little-endian file size][file bytes]`.
fn extract(mut payload: &[u8], dir: &Path) -> Result<(), String> {
    if let Some(parent) = dir.parent() {
        std::fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    }
    if dir.exists() {
        std::fs::remove_dir_all(dir).map_err(|e| e.to_string())?;
    }
    std::fs::create_dir_all(dir).map_err(|e| e.to_string())?;

    while !payload.is_empty() {
        let name_len = read_u32(&mut payload)? as usize;
        if name_len == 0 || name_len > 1024 || payload.len() < name_len {
            return Err("invalid file name in bundle".into());
        }
        let name_bytes = &payload[..name_len];
        payload = &payload[name_len..];
        let name = std::str::from_utf8(name_bytes).map_err(|_| "file name in bundle is not UTF-8")?;
        if name.contains('/') || name.contains('\\') || name == "." || name == ".." {
            return Err(format!("unsafe file name in bundle: {name}"));
        }
        let size = read_u64(&mut payload)? as usize;
        if payload.len() < size {
            return Err(format!("bundle is truncated while reading {name}"));
        }
        let bytes = &payload[..size];
        payload = &payload[size..];
        std::fs::write(dir.join(name), bytes).map_err(|e| format!("{name}: {e}"))?;
    }

    std::fs::write(dir.join(".ready"), VERSION).map_err(|e| e.to_string())
}

fn read_u32(input: &mut &[u8]) -> Result<u32, String> {
    let bytes: [u8; 4] = take(input, 4)?.try_into().map_err(|_| "invalid bundle header")?;
    Ok(u32::from_le_bytes(bytes))
}

fn read_u64(input: &mut &[u8]) -> Result<u64, String> {
    let bytes: [u8; 8] = take(input, 8)?.try_into().map_err(|_| "invalid bundle header")?;
    Ok(u64::from_le_bytes(bytes))
}

fn take<'a>(input: &mut &'a [u8], count: usize) -> Result<&'a [u8], String> {
    if input.len() < count {
        return Err("bundle is truncated".into());
    }
    let (head, tail) = input.split_at(count);
    *input = tail;
    Ok(head)
}

#[cfg(windows)]
fn error(message: &str) {
    use windows::Win32::UI::WindowsAndMessaging::{MB_ICONERROR, MB_OK, MessageBoxW};
    use windows::core::PCWSTR;

    let text: Vec<u16> = message.encode_utf16().chain(std::iter::once(0)).collect();
    let caption: Vec<u16> = "RafaelFM".encode_utf16().chain(std::iter::once(0)).collect();
    unsafe {
        MessageBoxW(
            None,
            PCWSTR(text.as_ptr()),
            PCWSTR(caption.as_ptr()),
            MB_OK | MB_ICONERROR,
        );
    }
}

#[cfg(not(windows))]
fn error(message: &str) {
    eprintln!("RafaelFM: {message}");
}
