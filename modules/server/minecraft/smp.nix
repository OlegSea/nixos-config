{
  pkgs,
  ...
}:
{
  imports = [ ./common.nix ];

  services.minecraft-servers.servers.smp = {
    enable = true;
    package = pkgs.fabricServers.fabric-26_3.override { jre_headless = pkgs.openjdk25_headless; };

    operators = {
      olegsea = "f423d004-b056-4f79-87b3-a0fc33cb9acf";
      bushbush = "7523d0d5-1640-45d1-bc38-12155a8efd30";
    };

    whitelist = {
      aromaxia = "2b180110-2325-489f-922f-b5e9a1fcbfbc";
      renter512 = "92e653a3-ca1e-4adc-929f-3e58a0c48a8c";
      ndoom = "70adda3c-65b1-4ae9-b5a3-2c9d8244e0c8";
      whodaddy = "230ab837-84d5-46f4-a374-f1c7b18e65f7";
      lessiplay = "57975c41-701e-46eb-a4a4-a739ab25cdfd";
      softi = "cd2780d0-252d-47e9-836a-37cf1eed2bb2";
      lasl = "53ff5fbc-3361-4b4e-9b7c-8ea41e90e49f";
      styl102 = "550766e8-1ee2-4ab8-9512-abf14911c199";
      kricostro = "77767908-994d-4f41-a286-52686cbd5c9b";
      whoatethefruit = "45a95915-3f68-471d-8436-ffb512c17810";
      turtletortois = "ea760326-6b04-4171-9165-2a028986c5e0";
      ifen7 = "c4dd4a06-6f3a-4324-bd45-a4fcea18f7c8";
      koivas = "fc68532b-ca83-49d5-8fe4-3b1cd974a4ad";
      speed_addict = "a48f177d-1cb1-4a0a-ae27-dec0371c5585";
      bunnymonsterrrr = "68cbce28-e525-42b4-afa3-aa3216e46e15";
      skibble = "504d6c57-44ce-4132-a5be-992afec66b2d";
    };

    serverProperties = {
      motd = "Candycane kingdom!!!!!!!!!";
      allow-flight = true;
      view-distance = 12;
      white-list = true;
      difficulty = "hard";
      server-port = 25500;
      spawn-protection = 0;
      level-seed = 8883383888011263481;
      initial-enabled-packs = "vanilla,afk-display,anti-enderman-grief,armor-statuses,multiplayer-sleep,player-head-drops,wandering-traders";
    };

    symlinks = {
      mods = pkgs.linkFarmFromDrvs "mods" (
        builtins.attrValues {
          a = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/VSNURh3q/versions/uJXIGMNg/c2me-fabric-mc26.3-0.4.2-alpha.0.126.jar";
            sha512 = "7667ed154f2115ea8076e0a25c5850f8224c4cbe0e899f236f1cc0528a772fdb9bd0c870f065af973fcfe39ddcb1f90464cdf1ad9e2c84a30e7e5e08e730fec5";
          };
          b = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/EsYqsGV4/versions/9zKJaj9v/sit%21-1.2.6.4%2B26.3.jar";
            sha512 = "4e6ffa81816571fcd69336406015d7f3daaf36709b8abaa5a72934db7138d1409e32ea2b9c4e324559041f7cdfaaee5cd3fdd7291b4e34e9e944ba2d4e0db683";
          };
          c = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/nhe4QKNC/fabric-api-0.169.0%2B26.3.jar";
            sha512 = "de3cf06d71059aeaf57f8e24ef32ca32316ef0d97b499998797807c30d87509868dad221d752658d50f0a4940342cd4dbe11ded3aa7a04b8c9c3c2c2c86b6772";
          };
          d = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/9s6osm5g/versions/x10ElkQ0/cloth-config-fabric-26.3.161.jar";
            sha512 = "6c258fd152cc37d54d08e39a28bcf1e0bf663079f5c49dcd38d4065d9ec74b902de0c65f2bcea0525ed35e4a25da76b0f4c5e88255799e3abca3426d838f86d5";
          };
          e = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/zVVpzurY/versions/EZmdLF7S/otterlib-0.4.0.2%2B26.3-fabric.jar";
            sha512 = "854daeddea696399fdf7630a1f9ff860d9dca260948dd7fb6f28b39b99b60e40965b731837fd8e3e87ff4e200ec9b209c6db396da83df4bf63cb73f945d4250c";
          };
          f = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/FlC9CXUY/versions/89M171Xc/armorstands-fabric-3.0.5%2B26.3.jar";
            sha512 = "5fc30140ecaae4b4a4720a52ba4d0401b02eb40f8545b51d16f756ae5f83796319c663b39db0d9d7d5cc33d33f5efc6a636329791a01bf2ce61858466b37e22b";
          };
          g = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/TQTTVgYE/versions/yt9oDFOj/fabric-carpet-26.3%2Bv260915.jar";
            sha512 = "7a479ba69eb5049cb94365d5044bd58c9f970c50b3484861fe3675f1917f7c99c1b1f50a5e01bdd9ded940d76a995539009a3656e05be2f513f20ec14de991a7";
          };
          h = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/zQhsx8KF/versions/ugTgbDlF/servux-fabric-26.3-0.12.3.jar";
            sha512 = "a6c399ae164a49328f8027d7b1d58a51fa7c7db0968ea149b5363142ba43baa9f7c7ff6c588e2dd9bd275ae46dda523dbdac110f549d8b8a60737256eea31d7f";
          };
          i = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/W9og9eYF/lithium-fabric-0.26.6%2Bmc26.3.jar";
            sha512 = "4c607a6088867b424d3b1ada329dc073090c617f85ca4eb8311bf415e57a499d4c0b02d6fbe3a54cadbe57b36cca6e16871371982dc4316bf37075fa95558403";
          };
          j = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/uXXizFIs/versions/d5ddUdiB/ferritecore-9.0.0-fabric.jar";
            sha512 = "d81fa97e11784c19d42f89c2f433831d007603dd7193cee45fa177e4a6a9c52b384b198586e04a0f7f63cd996fed713322578bde9a8db57e1188854ae5cbe584";
          };
          k = pkgs.fetchurl {
            url = "https://cdn.modrinth.com/data/fQEb0iXm/versions/UugdIYJw/krypton-0.3.2.jar";
            sha512 = "d1d57ebd41395b75b01f130cd9503eb8d208212424a399ff9f367f50be8fbc1c6472442b33c686e777c3148f6a609520e8fb732c755157c358cb207fd4d1123a";
          };

        }
      );
    };

    files = {
      "world/datapacks/afk-display.zip" = ../../../resources/minecraft/datapacks/afk-display.zip;
      "world/datapacks/anti-enderman-grief.zip" =
        ../../../resources/minecraft/datapacks/anti-enderman-grief.zip;
      "world/datapacks/armor-statuses.zip" = ../../../resources/minecraft/datapacks/armor-statuses.zip;
      "world/datapacks/multiplayer-sleep.zip" =
        ../../../resources/minecraft/datapacks/multiplayer-sleep.zip;
      "world/datapacks/player-head-drops.zip" =
        ../../../resources/minecraft/datapacks/player-head-drops.zip;
      "world/datapacks/silence-mobs.zip" = ../../../resources/minecraft/datapacks/silence-mobs.zip;
      "world/datapacks/track-raw-statistics.zip" =
        ../../../resources/minecraft/datapacks/track-raw-statistics.zip;
      "world/datapacks/wandering-traders.zip" =
        ../../../resources/minecraft/datapacks/wandering-traders.zip;
    };
  };
}
