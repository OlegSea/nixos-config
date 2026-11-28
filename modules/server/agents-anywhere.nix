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
      # Do NOT add proxy_set_header Host/X-Real-IP/X-Forwarded-* here: the
      # vhost's recommendedProxySettings include already sends them, and a
      # second copy makes nginx send two Host headers, which uvicorn rejects
      # with 400 "Invalid HTTP request received.".
      extraConfig = ''
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
        client_max_body_size 256m;
      '';
    };
  };

  security.acme.certs."agents.olegsea.ru".group = "nginx";
}
