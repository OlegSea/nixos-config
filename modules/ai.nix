{
  pkgs,
  llama-cpp,
  config,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    # (pkgs.callPackage ../packages/llamacpp.nix { })
    opencode
    (pkgs.callPackage ../packages/dsh-desktop-next.nix { })
    llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda
    (pkgs.callPackage ../packages/niri-computer-use.nix { })
    grim
  ];
  networking.firewall.allowedTCPPorts = [
    1234
    3443
    3080
  ];
  networking.firewall.allowedUDPPorts = [
    1234
    3443
    3080
  ];

  # Desktop access: ydotoold provides mouse/keyboard injection via uinput
  programs.ydotool.enable = true;
  users.users.olegsea.extraGroups = [ config.programs.ydotool.group ];
}
