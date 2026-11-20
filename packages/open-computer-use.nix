{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  nodejs,
  python3,
  at-spi2-core,
  gtk3,
  glib,
  gobject-introspection,
  pango,
  gdk-pixbuf,
  harfbuzz,
  graphene,
}:

let
  # The Linux runtime shells out to `python3` and drives the desktop through
  # PyGObject: Atspi for the accessibility tree/actions and Gdk for screenshots.
  pythonEnv = python3.withPackages (ps: [
    ps.pygobject3
    ps.pycairo
  ]);

  # Use the library outputs: on multi-output packages such as pango and glib
  # the GObject typelibs live in `lib`, not in the default `bin` output.
  giTypelibPath = lib.makeSearchPath "lib/girepository-1.0" (
    map lib.getLib [
      at-spi2-core
      gtk3
      glib
      gobject-introspection
      pango
      gdk-pixbuf
      harfbuzz
      graphene
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "open-computer-use";
  version = "1.1.5";

  # The npm package ships the prebuilt Go runtime for every platform, so
  # there is nothing to compile here: just unpack, prune and wrap.
  src = fetchurl {
    url = "https://registry.npmjs.org/open-computer-use/-/open-computer-use-${finalAttrs.version}.tgz";
    hash = "sha256-OOjpQq8spt1oXeZ5Rr5SS30nRYWHAfpEc7UvhG3NSME=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/node_modules/open-computer-use
    cp -r . $out/lib/node_modules/open-computer-use
    chmod -R u+w $out/lib/node_modules/open-computer-use

    # This package targets Linux only.
    rm -rf $out/lib/node_modules/open-computer-use/dist/windows
    rm -rf "$out/lib/node_modules/open-computer-use/dist/Open Computer Use.app"

    mkdir -p $out/bin
    for bin in ocu open-computer-use open-computer-use-mcp open-codex-computer-use-mcp; do
      makeWrapper ${lib.getExe nodejs} $out/bin/$bin \
        --add-flags $out/lib/node_modules/open-computer-use/bin/$bin \
        --prefix PATH : ${lib.makeBinPath [ pythonEnv ]} \
        --set GI_TYPELIB_PATH "${giTypelibPath}" \
        --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}"
    done

    runHook postInstall
  '';

  # dist/linux/*/open-computer-use is a statically linked Go binary.
  dontPatchELF = true;

  meta = {
    description = "Open-source Computer Use MCP server (open-computer-use)";
    homepage = "https://github.com/iFurySt/open-computer-use";
    license = lib.licenses.mit;
    mainProgram = "ocu";
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
