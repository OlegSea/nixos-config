{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../configs/server.nix
    ../../modules/server/copyparty.nix
    ../../modules/server/nfs.nix
    ../../modules/server/matrix.nix
#    ../../modules/server/lesspass.nix
    ../../modules/server/minecraft/smp.nix
    ../../modules/server/agents-anywhere.nix
  ];
}
