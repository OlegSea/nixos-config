{ pkgs, zapret-discord-youtube, ... }:
{
  # Zapret
  imports = [
    zapret-discord-youtube.nixosModules.withTestTools
  ];

  services.zapret-discord-youtube = {
    enable = true;
    configName = "general"; # Или любой конфиг из папки strategies (general, general (ALT), general (SIMPLE FAKE) и т.д.)
    gameFilter = "null"; # или "all", "tcp", "udp"
    youtubeWs = null;
    ipv6 = false;
    activeDiscordFake = null;
    activeGameFake = null;
    listGeneral = [
      "example.com"
      "test.org"
      "mysite.net"
    ];
    listExclude = [
      "ubisoft.com"
      "origin.com"
    ];
    ipsetAll = [
      "192.168.1.0/24"
      "10.0.0.1"
    ];
    ipsetExclude = [ "203.0.113.0/24" ];

    nfqwsAppend = [
      ''--filter-tcp=443 --hostlist="$ZAPRET_BASE/hostlists/list-github.txt" --payload=tls_client_hello --lua-desync=fake:blob=fake_default_tls:tcp_md5''
    ];
  };

  # VPN
  networking.firewall.trustedInterfaces = [ "tun" ];

  environment.systemPackages = with pkgs; [
    xray
    sing-box
  ];

  programs.throne = {
    enable = true;
    tunMode.enable = true;
  };

  security.wrappers = {
    xray = {
      owner = "root";
      group = "root";
      source = "${pkgs.xray}/bin/.xray-wrapped";
      capabilities = "cap_net_admin=ep";
    };

    sing-box = {
      owner = "root";
      group = "root";
      source = "${pkgs.sing-box}/bin/sing-box";
      capabilities = "cap_net_admin=ep";
    };

    throne-core = {
      owner = "root";
      group = "root";
      source = "${pkgs.throne.core}/bin/ThroneCore";
      capabilities = "cap_net_admin=ep";
    };
  };
}
