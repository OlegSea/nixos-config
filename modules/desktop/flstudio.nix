{
  pkgs,
  ...
}:
let
  wine = pkgs.wineWow64Packages.stagingFull;
  wineasio = pkgs.wineasio;

  # The nixpkgs wineasio closes over its DLL as wineasio64.dll, but the PE's
  # internal module name is wineasio.dll. Wine resolves the unix half by the
  # internal name, so expose it under both names via WINEDLLPATH.
  wineasio-overlay = pkgs.runCommand "wineasio-overlay" { } ''
    mkdir -p $out/x86_64-windows $out/x86_64-unix
    ln -s ${wineasio}/lib/wine/x86_64-windows/wineasio64.dll $out/x86_64-windows/wineasio.dll
    ln -s ${wineasio}/lib/wine/x86_64-windows/wineasio64.dll $out/x86_64-windows/wineasio64.dll
    ln -s ${wineasio}/lib/wine/x86_64-unix/wineasio64.dll.so $out/x86_64-unix/wineasio.dll.so
    ln -s ${wineasio}/lib/wine/x86_64-unix/wineasio64.dll.so $out/x86_64-unix/wineasio64.dll.so
  '';

  # FL Studio is a Windows-only DAW. It lives in its own prefix so the plugins
  # installed next to it share the same C: drive, and WineASIO bridges FL's ASIO
  # output to PipeWire's JACK implementation (no jackd needed).
  flstudio = pkgs.writeShellApplication {
    name = "flstudio";
    runtimeInputs = [
      wine
      pkgs.pipewire.jack
    ];
    text = ''
      export WINEPREFIX="''${WINEPREFIX:-$HOME/.wine-flstudio}"
      export WINEDEBUG="''${WINEDEBUG:--all}"
      export WINEDLLPATH="${wineasio-overlay}''${WINEDLLPATH:+:$WINEDLLPATH}"

      # FL 26 under Wine loops on "The MIDI input device is already allocated"
      # with Wine's ALSA MIDI driver active, which blocks the UI. Audio uses
      # winepipewire and is unaffected. Drop this override to test MIDI input.
      export WINEDLLOVERRIDES="winealsa.drv=d''${WINEDLLOVERRIDES:+;$WINEDLLOVERRIDES}"

      FL_EXE=""
      for candidate in "$WINEPREFIX"/drive_c/Program\ Files/Image-Line/FL\ Studio*/FL64.exe; do
        if [ -f "$candidate" ]; then
          FL_EXE="$candidate"
          break
        fi
      done

      if [ -z "$FL_EXE" ]; then
        echo "FL Studio is not installed in $WINEPREFIX" >&2
        echo "Run: flstudio-install /path/to/flstudio_win64_*.exe" >&2
        exit 1
      fi

      # A file manager passes Unix paths; FL needs a Windows path for .flp files.
      if [ "$#" -gt 0 ] && [ -e "$1" ]; then
        set -- "$(winepath -w "$1")" "''${@:2}"
      fi

      exec pw-jack wine "$FL_EXE" "$@"
    '';
  };

  # FL sometimes withdrawals its main X window (process keeps running, niri can
  # no longer see it). This re-maps the largest fl64.exe window.
  flstudio-show = pkgs.writeShellApplication {
    name = "flstudio-show";
    runtimeInputs = [ pkgs.xdotool ];
    text = ''
      export DISPLAY="''${DISPLAY:-:0}"

      best=""
      best_area=0
      while IFS= read -r id; do
        geo=$(xdotool getwindowgeometry --shell "$id" 2>/dev/null) || continue
        w=$(printf '%s\n' "$geo" | sed -n 's/^WIDTH=//p')
        h=$(printf '%s\n' "$geo" | sed -n 's/^HEIGHT=//p')
        [ -n "$w" ] && [ -n "$h" ] || continue
        area=$((w * h))
        if [ "$area" -gt "$best_area" ]; then
          best_area=$area
          best="$id"
        fi
      done < <(xdotool search --class 'fl64.exe' 2>/dev/null || true)

      if [ -z "$best" ]; then
        echo "No FL Studio window exists. Is it running? Start it with: flstudio" >&2
        exit 1
      fi

      echo "Re-mapping FL Studio window $best"
      xdotool windowmap "$best"
      xdotool windowraise "$best" || true
    '';
  };

  flstudio-wine = pkgs.writeShellApplication {
    name = "flstudio-wine";
    runtimeInputs = [ wine ];
    text = ''
      export WINEPREFIX="''${WINEPREFIX:-$HOME/.wine-flstudio}"
      export WINEDLLPATH="${wineasio-overlay}''${WINEDLLPATH:+:$WINEDLLPATH}"

      # Use winepath to turn Unix paths into Windows paths when an app needs a
      # file argument, e.g. flstudio-wine app.exe "$(winepath -w sample.wav)".
      exec wine "$@"
    '';
  };

  flstudio-install = pkgs.writeShellApplication {
    name = "flstudio-install";
    runtimeInputs = [
      wine
      pkgs.pipewire.jack
    ];
    text = ''
      installer="''${1:-}"
      if [ ! -f "$installer" ]; then
        echo "usage: flstudio-install /path/to/flstudio_win64_*.exe" >&2
        exit 1
      fi

      export WINEPREFIX="''${WINEPREFIX:-$HOME/.wine-flstudio}"
      export WINEDLLPATH="${wineasio-overlay}"

      if [ ! -d "$WINEPREFIX" ]; then
        echo "Creating Wine prefix at $WINEPREFIX"
        wineboot -u
      fi

      # WineASIO is an ASIO driver, so it goes into system32 of the prefix and
      # gets registered like any other COM DLL.
      install -Dm755 "${wineasio}/lib/wine/x86_64-windows/wineasio64.dll" \
        "$WINEPREFIX/drive_c/windows/system32/wineasio64.dll"
      wine regsvr32 /s wineasio64.dll

      # WineASIO defaults to a 1024-frame buffer; 128 frames @48 kHz is the
      # realistic floor over USB audio and is what the NUX Mighty Air needs.
      asio_key='HKCU\Software\Wine\WineASIO'
      wine reg add "$asio_key" /v 'Connect to hardware' /t REG_DWORD /d 1 /f
      wine reg add "$asio_key" /v 'Fixed buffersize' /t REG_DWORD /d 1 /f
      wine reg add "$asio_key" /v 'Number of inputs' /t REG_DWORD /d 2 /f
      wine reg add "$asio_key" /v 'Number of outputs' /t REG_DWORD /d 2 /f
      wine reg add "$asio_key" /v 'Preferred buffersize' /t REG_DWORD /d 128 /f

      wine "$installer"
    '';
  };
in
{
  environment.systemPackages = [
    wine
    wineasio
    pkgs.winetricks
    pkgs.alsa-utils
    flstudio
    flstudio-show
    flstudio-wine
    flstudio-install

    (pkgs.makeDesktopItem {
      name = "flstudio";
      desktopName = "FL Studio";
      genericName = "Digital Audio Workstation";
      comment = "FL Studio running under Wine";
      exec = "flstudio %f";
      icon = "audio-x-generic";
      categories = [
        "AudioVideo"
        "Audio"
        "Mixer"
      ];
      mimeTypes = [ "application/x-flp" ];
    })
  ];
}
