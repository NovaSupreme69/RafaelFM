// The icon and the version resource of rustyfiles-launcher.exe. It sits at the root of the install folder and of the portable zip as
// rustyfiles.exe, so it shows the app's icon; its version resource says plainly that it is the launcher (Velopack's stub was given the
// app's own identity while packing, the shape antivirus engines flag).
fn main() {
    // rafaelfm-bundle embeds this file through include_bytes!(concat!(env!("OUT_DIR"), "/payload.bin")).
    // Normal builds get an empty payload; the Windows release workflow points RAFAELFM_BUNDLE_PAYLOAD at the
    // packed portable folder before building that one binary.
    let out = std::path::PathBuf::from(std::env::var("OUT_DIR").unwrap());
    let payload_out = out.join("payload.bin");
    println!("cargo:rerun-if-env-changed=RAFAELFM_BUNDLE_PAYLOAD");
    match std::env::var_os("RAFAELFM_BUNDLE_PAYLOAD").filter(|p| !p.is_empty()) {
        Some(path) => {
            println!("cargo:rerun-if-changed={}", path.to_string_lossy());
            std::fs::copy(&path, &payload_out).expect("copy RafaelFM bundle payload");
        }
        None => {
            std::fs::write(&payload_out, b"").expect("write empty RafaelFM bundle payload");
        }
    }

    #[cfg(windows)]
    resources();
}

#[cfg(windows)]
fn resources() {
    let out = std::path::PathBuf::from(std::env::var("OUT_DIR").unwrap());
    let ver = std::env::var("CARGO_PKG_VERSION").unwrap();
    let n: Vec<u32> = ver.split(['.', '-', '+']).take(3).map(|p| p.parse().unwrap_or(0)).collect();
    let commas = format!("{},{},{},0", n.first().unwrap_or(&0), n.get(1).unwrap_or(&0), n.get(2).unwrap_or(&0));
    let icon = std::path::Path::new(&std::env::var("CARGO_MANIFEST_DIR").unwrap()).join("../rf-app/assets/rustyfiles.ico");
    println!("cargo:rerun-if-changed={}", icon.display());
    let icon = icon.display().to_string().replace('\\', "/");
    let rc = format!(
        "1 ICON \"{icon}\"\n1 VERSIONINFO\nFILEVERSION {commas}\nPRODUCTVERSION {commas}\nFILEOS 0x40004\nFILETYPE 0x1\nBEGIN\n  BLOCK \"StringFileInfo\"\n  BEGIN\n    BLOCK \"040904B0\"\n    BEGIN\n      VALUE \"CompanyName\", \"Gelen Medya\"\n      VALUE \"FileDescription\", \"rustyfiles launcher\"\n      VALUE \"ProductName\", \"rustyfiles\"\n      VALUE \"FileVersion\", \"{ver}\"\n      VALUE \"ProductVersion\", \"{ver}\"\n      VALUE \"OriginalFilename\", \"rustyfiles-launcher.exe\"\n      VALUE \"LegalCopyright\", \"MIT License\"\n    END\n  END\n  BLOCK \"VarFileInfo\"\n  BEGIN\n    VALUE \"Translation\", 0x0409, 0x04B0\n  END\nEND\n"
    );
    let path = out.join("launcher.rc");
    std::fs::write(&path, rc).expect("write launcher.rc");
    embed_resource::compile_for(&path, ["rustyfiles-launcher", "rustyfiles-open"], embed_resource::NONE)
        .manifest_optional()
        .expect("embed the launcher's resources");
    let rf = format!(
        "1 ICON \"{icon}\"\n1 VERSIONINFO\nFILEVERSION {commas}\nPRODUCTVERSION {commas}\nFILEOS 0x40004\nFILETYPE 0x1\nBEGIN\n  BLOCK \"StringFileInfo\"\n  BEGIN\n    BLOCK \"040904B0\"\n    BEGIN\n      VALUE \"CompanyName\", \"RafaelFM contributors\"\n      VALUE \"FileDescription\", \"RafaelFM launcher\"\n      VALUE \"ProductName\", \"RafaelFM\"\n      VALUE \"FileVersion\", \"{ver}\"\n      VALUE \"ProductVersion\", \"{ver}\"\n      VALUE \"OriginalFilename\", \"RafaelFM.exe\"\n      VALUE \"LegalCopyright\", \"MIT License\"\n    END\n  END\n  BLOCK \"VarFileInfo\"\n  BEGIN\n    VALUE \"Translation\", 0x0409, 0x04B0\n  END\nEND\n"
    );
    let rf_path = out.join("rafaelfm.rc");
    std::fs::write(&rf_path, &rf).expect("write rafaelfm.rc");
    embed_resource::compile_for(&rf_path, ["rafaelfm"], embed_resource::NONE).manifest_optional().expect("embed RafaelFM launcher resources");
    let bundle = rf
        .replace("\"RafaelFM launcher\"", "\"RafaelFM single-file bundle\"")
        .replace("\"RafaelFM.exe\"", "\"RafaelFM-Windows-x64.exe\"");
    let bundle_path = out.join("rafaelfm-bundle.rc");
    std::fs::write(&bundle_path, bundle).expect("write rafaelfm-bundle.rc");
    embed_resource::compile_for(&bundle_path, ["rafaelfm-bundle"], embed_resource::NONE).manifest_optional().expect("embed RafaelFM bundle resources");
    // directlook.exe: DirectLook's own icon and name, so Task Manager's startup list and the tray keep telling it from rustyfiles
    let dl_icon = std::path::Path::new(&std::env::var("CARGO_MANIFEST_DIR").unwrap()).join("../rf-app/assets/directlook.ico");
    println!("cargo:rerun-if-changed={}", dl_icon.display());
    let dl_icon = dl_icon.display().to_string().replace('\\', "/");
    let dl = format!(
        "1 ICON \"{dl_icon}\"\n1 VERSIONINFO\nFILEVERSION {commas}\nPRODUCTVERSION {commas}\nFILEOS 0x40004\nFILETYPE 0x1\nBEGIN\n  BLOCK \"StringFileInfo\"\n  BEGIN\n    BLOCK \"040904B0\"\n    BEGIN\n      VALUE \"CompanyName\", \"Gelen Medya\"\n      VALUE \"FileDescription\", \"DirectLook\"\n      VALUE \"ProductName\", \"rustyfiles\"\n      VALUE \"FileVersion\", \"{ver}\"\n      VALUE \"ProductVersion\", \"{ver}\"\n      VALUE \"OriginalFilename\", \"directlook.exe\"\n      VALUE \"LegalCopyright\", \"MIT License\"\n    END\n  END\n  BLOCK \"VarFileInfo\"\n  BEGIN\n    VALUE \"Translation\", 0x0409, 0x04B0\n  END\nEND\n"
    );
    let dl_path = out.join("directlook.rc");
    std::fs::write(&dl_path, dl).expect("write directlook.rc");
    embed_resource::compile_for(&dl_path, ["directlook"], embed_resource::NONE).manifest_optional().expect("embed DirectLook's resources");
}
