{
  lib,
  rustPlatform,
  src,
  unstable ? false,
  pkg-config,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  stdenv,
  alsa-lib,
  gtk3,
  libayatana-appindicator,
  libevdev,
  libGL,
  libglvnd,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  libxtst,
  mesa,
  udev,
  wayland,
  xdotool,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = if unstable then "mantle-unstable" else "mantle";
  version =
    let
      upstreamVersion = (lib.importTOML "${finalAttrs.src}/Cargo.toml").package.version;
      date = lib.substring 0 8 finalAttrs.src.lastModifiedDate;
    in
    upstreamVersion + lib.optionalString unstable "-unstable-${date}-${finalAttrs.src.shortRev}";

  __structuredAttrs = true;

  inherit src;
  cargoLock = {
    lockFile = "${finalAttrs.src}/Cargo.lock";
    # The lockfile pins rdev by Git commit.
    allowBuiltinFetchGit = true;
  };

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    alsa-lib
    gtk3
    libayatana-appindicator
    libevdev
    libGL
    libglvnd
    libx11
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    libxtst
    mesa
    udev
    wayland
    xdotool
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "mantle";
      desktopName = "Mantle";
      genericName = "LIFX Controller";
      comment = "Discover and control LIFX smart lights";
      exec = "mantle";
      icon = "mantle";
      terminal = false;
      categories = [ "Utility" ];
    })
  ];

  # Mantle creates logs in the current working directory, so we move it to a consistent location.
  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/mantle \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.buildInputs} \
      --run 'dir="''${XDG_STATE_HOME:-$HOME/.local/state}/mantle"; mkdir -p "$dir"; cd "$dir"'

    install -Dm644 res/logo32.png $out/share/icons/hicolor/32x32/apps/mantle.png
  '';

  checkFlags = [
    "--skip=app::tests::tray_menu_creation_requires_gtk_init"
  ];

  meta = {
    description = "Desktop application for discovering and controlling LIFX smart lights";
    homepage = "https://github.com/samclane/mantle";
    changelog = "https://github.com/samclane/mantle/releases";
    license = lib.licenses.mit;
    maintainers = [
      {
        name = "Jake Park";
        github = "JakeHPark";
        githubId = 268660459;
      }
    ];
    mainProgram = "mantle";
    platforms = [ "x86_64-linux" ];
  };
})
