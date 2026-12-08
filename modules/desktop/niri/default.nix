{
  pkgs,
  niri,
  ...
}:
{
  imports = [
    niri.nixosModules.niri
    ./autostart.nix
    ./input.nix
    ./keybinds.nix
    ./outputs.nix
    ./rules.nix
  ];
  programs.niri.package = pkgs.niri;
  programs.niri.enable = true;
  security.polkit.enable = true; # polkit
  security.pam.services.swaylock = { };
  systemd.user.services.orca.enable = false;

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-wlr
      pkgs.xdg-desktop-portal-gtk
      pkgs.xdg-desktop-portal-gnome
    ];
    config.niri."org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
  };

  environment.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    ALSA_PLUGIN_DIR = "/run/current-system/sw/lib/alsa-lib";
  };

  environment.systemPackages = with pkgs; [
    swaylock
    swayidle
    xwayland-satellite
    wl-clipboard
    playerctl
    pavucontrol
    upower
    libnotify
    brightnessctl
    cliphist
    hyprshot
    swaybg
  ];

  hm = {
    programs.niri = {
      settings = {
        screenshot-path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
      };
    };
  };
}
