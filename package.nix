{lib, rustPlatform, pkg-config, makeWrapper, wayland, libxkbcommon, libGL,
 libx11, libxcursor, libxi, libxrandr, libxcb, wl-clipboard, noto-fonts-color-emoji}:
rustPlatform.buildRustPackage {
  pname = "glyphflick";
  version = "1.0.0";
  src = lib.cleanSource ./.;
  cargoLock = {
    lockFile = ./Cargo.lock;
    # The upstream lockfile pins egui to a Git revision.
    allowBuiltinFetchGit = true;
  };
  nativeBuildInputs = [pkg-config makeWrapper];
  buildInputs = [wayland libxkbcommon libGL libx11 libxcursor libxi libxrandr libxcb];
  # Keep the color font available at a deterministic Nix store path.
  postPatch = ''
    substituteInPlace src/fonts.rs \
      --replace-fail '    "/usr/share/fonts/noto/NotoColorEmoji.ttf",' \
      '    "${noto-fonts-color-emoji}/share/fonts/noto/NotoColorEmoji.ttf",'
  '';
  postFixup = ''
    wrapProgram "$out/bin/glyphflick" \
      --prefix PATH : ${lib.makeBinPath [wl-clipboard]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [libGL wayland libxkbcommon]}
  '';
  meta = {
    description = "Wayland glyph picker";
    license = with lib.licenses; mit;
    mainProgram = "glyphflick";
    platforms = lib.platforms.linux;
  };
}
