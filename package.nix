{lib, rustPlatform, pkg-config, patchelf, wayland, libxkbcommon,
 wl-clipboard, noto-fonts-color-emoji}:
rustPlatform.buildRustPackage {
  pname = "glyphflick";
  version = "1.0.0";
  src = lib.cleanSource ./.;
  cargoLock = {
    lockFile = ./Cargo.lock;
    # Upstream pins egui to a Git revision. Nix fetches that revision
    # when importing the Cargo lockfile.
    allowBuiltinFetchGit = true;
  };
  nativeBuildInputs = [pkg-config patchelf];
  buildInputs = [wayland libxkbcommon];

  # Resolve the font and clipboard executable directly in the package.
  # No shell launcher is needed on the latency-sensitive startup path.
  postPatch = ''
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
