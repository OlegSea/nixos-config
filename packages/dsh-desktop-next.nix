{
  lib,
  appimageTools,
  fetchurl,
  makeWrapper,
  runCommand,
  stdenvNoCC,
}:

# DSH NEXT ("DSH Desktop") is a community desktop client that bundles DeepSeek
# Harness (upstream 0.2.2-rc.5) with Electron, the local host service, a plugin
# market and a recovery mode.
#
# Upstream only publishes deb/AppImage/tar.gz for Linux, so this repackages the
# AppImage: appimageTools builds an FHS environment and extracts the AppDir, and
# we add the desktop entry and icons the FHS wrapper does not install.
let
  pname = "dsh-desktop-next";
  version = "2.0.24-next";

  assets = {
    x86_64-linux = {
      file = "x86_64.AppImage";
      hash = "sha256-sd7ZyxtGobJ0G6dCOv6ZZWAI10bmBmjLFpgPdrPk+8I=";
    };
    aarch64-linux = {
      file = "arm64.AppImage";
      hash = "sha256-geTEnT0NcZJvHi2Mi4ugAvlf9FpO23fEja3AmBDSlU4=";
    };
  };

  system = stdenvNoCC.hostPlatform.system;
  asset = assets.${system} or (throw "dsh-desktop-next is not packaged for ${system}");

  src = fetchurl {
    url = "https://github.com/anywhere-labs/dsh-desktop/releases/download/v${version}/DSH-NEXT-${version}-${asset.file}";
    inherit (asset) hash;
  };

  # AppImage AppRun script, binary, icons and .desktop file.
  extracted = appimageTools.extract {
    inherit pname version src;
  };

  # FHS environment that runs the AppImage contents with the libraries Electron
  # and the bundled DSH runtime expect.
  app = appimageTools.wrapType2 {
    inherit pname version src;
  };
in
runCommand "${pname}-${version}"
  {
    nativeBuildInputs = [ makeWrapper ];

    meta = {
      description = "DSH Desktop, a desktop client bundling DeepSeek Harness";
      longDescription = ''
        DSH NEXT (DSH Desktop) wraps DeepSeek Harness in a native desktop app:
        Electron window, tray, terminal, plugin market, remote control and a
        recovery mode that can start even when a plugin breaks the harness.
      '';
      homepage = "https://www.dshdesktop.cn";
      license = lib.licenses.mit;
      mainProgram = pname;
      platforms = builtins.attrNames assets;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  }
  ''
    mkdir -p $out/bin $out/share/applications $out/share/icons

    makeWrapper ${app}/bin/${pname} $out/bin/${pname}

    install -Dm644 ${extracted}/${pname}.desktop $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail "Exec=AppRun" "Exec=${pname}"

    cp -r ${extracted}/usr/share/icons/hicolor $out/share/icons/
  ''
