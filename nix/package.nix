{ lib
, rustPlatform
, fetchFromGitHub
, pkg-config
, libxcb
, libxkbcommon
, freetype
, fontconfig
, libGL
, vulkan-loader
, wayland
, zstd
}:

rustPlatform.buildRustPackage rec {
  pname = "rafaelfm";
  version = "1.3.5-beta.2";

  src = fetchFromGitHub {
    owner = "NovaSupreme69";
    repo = "RafaelFM";
    tag = "rafaelfm-v${version}";
    hash = "sha256-I4nsRHPQAWALV8cR9hwhbNssZYwyaoYdMu8gegD8j3A=";
  };

  cargoLock = {
    lockFile = "${src}/Cargo.lock";
    outputHashes = {
      "accesskit_windows-0.35.3" = "sha256-FicUB5/G2Glt1cIfrXKzvJOlEplrsPVVQDEzsJY6ibM=";
      "filmcraft-aac-0.8.0" = "sha256-9FlV7Lsk95kRMvBTKE1VXU0I2LI/wT7p1msQARBwSZQ=";
      "xim-ctext-0.3.0" = "sha256-pRT4Sz1JU9ros47/7pmIW9kosWOGMOItcnNd+VrvnpE=";
      "zed-font-kit-0.14.1-zed" = "sha256-KXygi0olNQi5yM8eaJVykNDtbPMDjT+cWPBF8UrtXR4=";
    };
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libxcb
    libxkbcommon
    freetype
    fontconfig
    libGL
    vulkan-loader
    wayland
    zstd
  ];

  cargoBuildFlags = [ "-p" "rf-app" "--bin" "rustyfiles" ];
  doCheck = false;

  postInstall = ''
    ln -s rustyfiles $out/bin/rafaelfm
    install -Dm644 packaging/linux/rafaelfm.desktop $out/share/applications/rafaelfm.desktop
    install -Dm644 crates/rf-app/assets/rustyfiles.png $out/share/icons/hicolor/256x256/apps/rafaelfm.png
    install -Dm644 crates/rf-app/assets/rustyfiles.svg $out/share/icons/hicolor/scalable/apps/rafaelfm.svg
    install -Dm644 packaging/linux/copyright $out/share/doc/rafaelfm/copyright
    mkdir -p $out/share/doc/rafaelfm
    install -m644 README.md CREDITS.md THIRD-PARTY-NOTICES.md LICENSE $out/share/doc/rafaelfm/
  '';

  meta = with lib; {
    description = "Fast native file manager with working Linux drag and drop";
    homepage = "https://github.com/NovaSupreme69/RafaelFM";
    license = licenses.mit;
    mainProgram = "rafaelfm";
    platforms = platforms.linux;
    maintainers = with maintainers; [ ];
  };
}
