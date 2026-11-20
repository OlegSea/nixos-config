{
  description = "My config";

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      flakeDir = "/home/olegsea/nixos-config";
      lib = nixpkgs.lib;
    in
    {
      nixosConfigurations = (import ./systems { inherit lib inputs flakeDir; }).nixosConfigurations;
    };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Keep the working Zen kernel independent of regular flake updates.
    nixpkgs-kernel.url = "github:NixOS/nixpkgs/f4a03c008967841f2a0b3cb7c436fc6fc31671f6";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    winapps = {
      url = "github:winapps-org/winapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mcsr-nixos = {
      url = "https://git.uku3lig.net/uku/mcsr-nixos/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    duckgame = {
      url = "github:klof44/DuckGameRebuilt-Nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    storytold.url = "github:storytold/craft-launcher";

    nixcord.url = "github:FlameFlag/nixcord";

    spicetify-nix.url = "github:Gerg-L/spicetify-nix";

    lazyvim.url = "github:pfassina/lazyvim-nix";

    copyparty.url = "github:9001/copyparty";

    llama-cpp.url = "github:PrismML-Eng/llama.cpp";

    nix-openclaw.url = "github:openclaw/nix-openclaw";

    nix-minecraft.url = "github:Infinidoge/nix-minecraft";

    nix-gaming.url = "github:fufexan/nix-gaming";

    musnix.url = "github:musnix/musnix";
  };
}
