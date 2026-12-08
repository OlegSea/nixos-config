{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  libxkbcommon,
  grim,
  libnotify,
  systemd,
}:

# Prebuilt release binary. Upstream is a Rust MCP server; building it needs
# Rust 1.99, so we take the published tarball and patch its ELF interpreters.
stdenv.mkDerivation (finalAttrs: {
  pname = "niri-computer-use";
  version = "0.1.8";

  src = fetchurl {
    url = "https://github.com/ayagmar/niri-computer-use/releases/download/v${finalAttrs.version}/niri-computer-use-${finalAttrs.version}-x86_64-linux.tar.gz";
    hash = "sha256-D18onSTo6xVV8Vl434ZjB9fQGKYjt1Ek5Z5yw+Sho0I=";
  };

  sourceRoot = "niri-computer-use-${finalAttrs.version}-x86_64-linux";

  nativeBuildInputs = [ autoPatchelfHook ];

  buildInputs = [
    libxkbcommon
    stdenv.cc.cc.lib
  ];

  # Runtime helpers the server shells out to: grim for screenshots, notify-send
  # for lease confirmations, loginctl (systemd) for the screen-lock check.
  runtimeDependencies = [
    grim
    libnotify
    systemd
  ];

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 niri-computer-use $out/bin/niri-computer-use

    # Agent skill shipped with the release, kept for reference/installation.
    mkdir -p $out/share/niri-computer-use
    cp -r skills $out/share/niri-computer-use/
    cp README.md CHANGELOG.md LICENSE THIRD-PARTY-LICENSES.txt $out/share/niri-computer-use/

    runHook postInstall
  '';

  meta = {
    description = "MCP server for AI agents to observe and drive a niri Wayland desktop";
    homepage = "https://github.com/ayagmar/niri-computer-use";
    license = lib.licenses.mit;
    mainProgram = "niri-computer-use";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
