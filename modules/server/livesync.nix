{ config, lib, pkgs, ... }:
let
  dbName = "notes";
  syncUser = "sync";
  couch = "http://127.0.0.1:5984";
in
{
  # CouchDB for Obsidian Self-hosted LiveSync. Bound to loopback; nginx
  # terminates TLS on sync.olegsea.ru.
  #
  # The admin password is NOT set through services.couchdb.adminPass (that
  # would land in /nix/store). It comes from secrets/couchdb-admin.age as an
  # extra config file. CouchDB hashes it and persists the hash into
  # /var/lib/couchdb/local.ini, which is the *last* ini file read, so if you
  # rotate the secret you must also delete the [admins] section from
  # /var/lib/couchdb/local.ini before restarting.
  services.couchdb = {
    enable = true;
    adminUser = "admin";
    extraConfigFiles = [ config.age.secrets.couchdb-admin.path ];
    extraConfig = {
      chttpd = {
        require_valid_user = true;
        enable_cors = true;
        max_http_request_size = 4294967296;
      };
      httpd."WWW-Authenticate" = ''Basic realm="couchdb"'';
      cors = {
        credentials = true;
        origins = "app://obsidian.md,capacitor://localhost,http://localhost";
        headers = "accept, authorization, content-type, origin, referer";
      };
      couchdb = {
        max_document_size = 50000000; # the plugin refuses anything lower
        single_node = true;
      };
    };
  };

  age.secrets.couchdb-admin = {
    owner = "couchdb";
    group = "couchdb";
    mode = "0400";
  };

  # Creates the database and the non-admin sync user, and locks the db down to
  # that user. Idempotent: safe to run on every boot.
  systemd.services.livesync-bootstrap = {
    description = "Create LiveSync database, user and security object";
    wantedBy = [ "multi-user.target" ];
    wants = [ "couchdb.service" ];
    after = [ "couchdb.service" ];
    path = [ pkgs.curl pkgs.jq pkgs.coreutils pkgs.gnused ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      Restart = "on-failure";
      RestartSec = 5;
    };
    script = ''
      set -euo pipefail
      base="${couch}"
      admin_pw=$(sed -n 's/^admin *= *//p' ${config.age.secrets.couchdb-admin.path} | head -n1)
      sync_pw=$(cat ${config.age.secrets.livesync-pass.path})

      as_admin() {
        printf 'user = "admin:%s"\n' "$admin_pw" | curl -sS --fail-with-body --config - "$@"
      }

      # Wait for couchdb to answer, and fail loudly if it never does.
      ready=""
      for _ in $(seq 1 60); do
        code=$(printf 'user = "admin:%s"\n' "$admin_pw" | curl -s -o /dev/null -w '%{http_code}' --config - "$base/" || true)
        if [ "$code" = "200" ]; then ready=1; break; fi
        sleep 2
      done
      [ -n "$ready" ] || { echo "couchdb did not become ready" >&2; exit 1; }

      if ! as_admin -o /dev/null "$base/${dbName}" 2>/dev/null; then
        as_admin -X PUT "$base/${dbName}" >/dev/null
      fi

      existing=$(as_admin "$base/_users/org.couchdb.user:${syncUser}" 2>/dev/null || echo '{}')
      rev=$(printf '%s' "$existing" | jq -r '._rev // ""')
      doc=$(jq -nc --arg p "$sync_pw" --arg r "$rev" \
        '{_id:"org.couchdb.user:${syncUser}",name:"${syncUser}",type:"user",roles:["${syncUser}"],password:$p}
         + (if $r == "" then {} else {_rev:$r} end)')
      umask 077
      printf '%s' "$doc" > /run/livesync-user.json
      as_admin -X PUT -H 'Content-Type: application/json' \
        --data-binary @/run/livesync-user.json \
        "$base/_users/org.couchdb.user:${syncUser}" >/dev/null
      rm -f /run/livesync-user.json

      as_admin -X PUT -H 'Content-Type: application/json' \
        -d '{"admins":{"names":["admin"],"roles":[]},"members":{"names":["${syncUser}"],"roles":[]}}' \
        "$base/${dbName}/_security" >/dev/null
    '';
  };

  # Nightly logical backup: replicate into notes-backup-YYYYMMDD and keep 30
  # days. Cheaper and safer than copying .couch files while the server runs.
  systemd.services.livesync-backup = {
    description = "Replicate the LiveSync database into a dated backup db";
    after = [ "couchdb.service" ];
    wants = [ "couchdb.service" ];
    path = [ pkgs.curl pkgs.jq pkgs.coreutils pkgs.gnused ];
    serviceConfig.Type = "oneshot";
    script = ''
      set -euo pipefail
      base="${couch}"
      admin_pw=$(sed -n 's/^admin *= *//p' ${config.age.secrets.couchdb-admin.path} | head -n1)
      as_admin() {
        printf 'user = "admin:%s"\n' "$admin_pw" | curl -sS --fail-with-body --config - "$@"
      }

      target="notes-backup-$(date +%Y%m%d)"
      as_admin -X PUT "$base/$target" >/dev/null 2>&1 || true
      as_admin -X POST -H 'Content-Type: application/json' \
        -d "{\"source\":\"${dbName}\",\"target\":\"$target\"}" \
        "$base/_replicate" | jq -e '.ok == true' >/dev/null

      cutoff=$(date -d "30 days ago" +%Y%m%d)
      as_admin "$base/_all_dbs" \
        | jq -r '.[] | select(test("^notes-backup-[0-9]{8}$"))' \
        | while read -r db; do
            d=''${db#notes-backup-}
            if [ "$d" -lt "$cutoff" ]; then
              as_admin -X DELETE "$base/$db" >/dev/null
            fi
          done
    '';
  };

  systemd.timers.livesync-backup = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "03:30";
      Persistent = true;
    };
  };

  services.nginx.virtualHosts."sync.olegsea.ru" = {
    enableACME = true;
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:5984";
      extraConfig = ''
        proxy_buffering off; # mandatory for LiveSync fast-fetch
        client_max_body_size 0;
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
      '';
    };
    # Fauxton is not needed remotely; admin work happens over ssh + curl.
    locations."/_utils" = {
      return = "403";
    };
  };

  security.acme.certs."sync.olegsea.ru".group = "nginx";
}
