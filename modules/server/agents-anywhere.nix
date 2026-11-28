{ ... }:
{
  # Agents Anywhere self-hosted server (the Docker Compose stack lives in
  # ~/agents-anywhere and publishes 127.0.0.1:5174). nginx terminates TLS and
  # proxies, including the WebSocket upgrades the live Timeline needs.
  services.nginx.virtualHosts."agents.olegsea.ru" = {
    enableACME = true;
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:5174";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
        client_max_body_size 256m;
      '';
    };
  };

  security.acme.certs."agents.olegsea.ru".group = "nginx";
}
