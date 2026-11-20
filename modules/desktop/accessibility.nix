{
  # AT-SPI accessibility bus.
  #
  # NixOS ships with the accessibility bridge off: when
  # `services.gnome.at-spi2-core` is disabled it exports NO_AT_BRIDGE=1 and
  # GTK_A11Y=none, and nothing provides the org.a11y.Bus D-Bus service. As a
  # result GTK and Chromium/Electron apps (Spotify, Discord, Vivaldi, ...) never
  # register with the a11y bus and assistive tooling cannot read their windows.
  #
  # Enabling this installs at-spi2-core, drops the disabling variables and makes
  # org.a11y.Bus activatable, so the bus exists for the whole session.
  services.gnome.at-spi2-core.enable = true;

  # Start the launcher together with the graphical session instead of leaving
  # the D-Bus name unowned until the first client asks for it.
  systemd.user.services.at-spi-dbus-bus.wantedBy = [ "graphical-session.target" ];

  # at-spi2-core only reports accessibility as enabled (org.a11y.Status) when
  # this key is set. Chromium-based apps use it to decide whether to expose
  # their accessibility tree, so without it they stay invisible.
  hm.dconf.settings."org/gnome/desktop/interface".toolkit-accessibility = true;
}
