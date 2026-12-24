{lib, rustPlatform, pkg-config, patchelf, wayland, libxkbcommon,
 wl-clipboard, noto-fonts-color-emoji, fetchFromGitHub}: let
  eguiSrc = fetchFromGitHub {
    owner = "emilk";
    repo = "egui";
    rev = "f2de65f636cdc7bbf662b4a5482f1385ce2a0bb9";
    hash = "sha256-xE8/l3+hnLO+sa4x8YeDELMP2oj9OSOzz2k6TlRElAI=";
  };
in
rustPlatform.buildRustPackage {
  pname = "glyphflick";
  version = "1.0.0";
  src = lib.cleanSource ./.;
  cargoLock.lockFile = ./nix/Cargo.lock;
  nativeBuildInputs = [pkg-config patchelf];
  buildInputs = [wayland libxkbcommon];

  # Resolve the font and clipboard executable directly in the package.
  # No shell launcher is needed on the latency-sensitive startup path.
  postPatch = ''
    # Use the exact pinned egui checkout without Cargo fetching Git.
    cp ${./nix/Cargo.lock} Cargo.lock
    substituteInPlace Cargo.toml \
      --replace-fail 'egui = { git = "https://github.com/emilk/egui.git", rev = "f2de65f636cdc7bbf662b4a5482f1385ce2a0bb9", ' 'egui = { path = "${eguiSrc}/crates/egui", ' \
      --replace-fail 'egui-winit = { git = "https://github.com/emilk/egui.git", rev = "f2de65f636cdc7bbf662b4a5482f1385ce2a0bb9", ' 'egui-winit = { path = "${eguiSrc}/crates/egui-winit", ' \
      --replace-fail 'epaint = { git = "https://github.com/emilk/egui.git", rev = "f2de65f636cdc7bbf662b4a5482f1385ce2a0bb9", ' 'epaint = { path = "${eguiSrc}/crates/epaint", ' \
      --replace-fail 'epaint_default_fonts = { git = "https://github.com/emilk/egui.git", rev = "f2de65f636cdc7bbf662b4a5482f1385ce2a0bb9", ' 'epaint_default_fonts = { path = "${eguiSrc}/crates/epaint_default_fonts", '

    substituteInPlace src/fonts.rs \
      --replace-fail '    "/usr/share/fonts/noto/NotoColorEmoji.ttf",' \
      '    "${noto-fonts-color-emoji}/share/fonts/noto/NotoColorEmoji.ttf",'
    substituteInPlace src/clipboard.rs \
      --replace-fail 'Command::new("wl-copy")' 'Command::new("${wl-clipboard}/bin/wl-copy")'
  '';
  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath [wayland libxkbcommon]} "$out/bin/glyphflick"
  '';
  meta = {
    description = "Wayland glyph picker";
    mainProgram = "glyphflick";
    platforms = lib.platforms.linux;
  };
}
