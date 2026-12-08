{
  services.gnome.at-spi2-core.enable = true;

  systemd.user.services.at-spi-dbus-bus.wantedBy = [ "graphical-session.target" ];

  hm.dconf.settings."org/gnome/desktop/interface".toolkit-accessibility = true;
}
