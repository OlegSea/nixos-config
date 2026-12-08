{ config, pkgs, ... }:
{
  environment.systemPackages = [ pkgs.rclone ];

  # rclone.conf is rendered by a *user* service, so the WebDAV password has to
  # be readable by olegsea (agenix defaults to root-only).
  age.secrets.rclone-pass = {
    owner = "olegsea";
    mode = "0400";
  };

  hm.programs.rclone = {
    # This is what renders ~/.config/rclone/rclone.conf and injects the secret.
    # It was missing, so the mount kept starting without a config file.
    enable = true;

    remotes = {
      olegdesktop-dav = {
        config = {
          type = "webdav";
          url = "http://46.138.252.231:3210";
          vendor = "owncloud";
          pacer_min_sleep = "0.01ms";
          user = "olegsea";
        };
        secrets = {
          pass = config.age.secrets.rclone-pass.path;
        };
      };
    };
  };

  hm.systemd.user.services.rclone-webdav-mount = {
    Unit = {
      Description = "WebDAV home server mount";
      Requires = [ "rclone-config.service" ];
      After = [ "rclone-config.service" ];
    };
    Install = {
      WantedBy = [ "default.target" ];
    };

    Service =
      let
        mountDir = "/home/olegsea/Share";
      in
      {
        Type = "simple";
        ExecStartPre = "/run/current-system/sw/bin/mkdir -p ${mountDir}";
        ExecStart = "${pkgs.rclone}/bin/rclone mount --vfs-cache-mode writes --dir-cache-time 5s olegdesktop-dav: ${mountDir}";
        # Only fusermount3 exists on NixOS; the old path never existed.
        ExecStop = "-/run/wrappers/bin/fusermount3 -u ${mountDir}";
        Restart = "on-failure";
        RestartSec = "10s";
        # $PATH was not expanded by systemd; give rclone a real one so it can
        # find the setuid fusermount3 wrapper.
        Environment = [ "PATH=/run/wrappers/bin:/run/current-system/sw/bin" ];
      };
  };
}
