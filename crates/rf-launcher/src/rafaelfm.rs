//! RafaelFM.exe: the friendly entry point inside the Windows portable folder. The real application is `rustyfiles.exe`
//! (its name is kept so profiles, helper processes and shell integrations continue to find it); this tiny launcher
//! starts that program next to it with the same arguments and lets its window come to the foreground.

#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::process::{Command, ExitCode};

fn main() -> ExitCode {
    let Ok(me) = std::env::current_exe() else { return ExitCode::FAILURE };
    let app = me.with_file_name("rustyfiles.exe");
    if !app.exists() {
        return ExitCode::FAILURE;
    }
    match Command::new(&app).args(std::env::args_os().skip(1)).spawn() {
        Ok(child) => {
            // the app's window may come to the front: it was the user who started it
            let _ = unsafe { windows::Win32::UI::WindowsAndMessaging::AllowSetForegroundWindow(child.id()) };
            ExitCode::SUCCESS
        }
        Err(_) => ExitCode::FAILURE,
    }
}
