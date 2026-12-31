{pkgs, ...}: {
  services.vaultwarden = {
    enable = true;
    package = pkgs.vaultwarden-postgres;
    dbBackend = "postgresql";
    config = {
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;

      DOMAIN = "https://bw.sapphicco.de";
      ALLOW_SIGNUPS = false;
      USE_SENDMAIL = false;
    };
    configurePostgres = true;
    environmentFile = "/etc/secrets/vaultwarden/vaultwarden.env";
  };

  services.cloudflared = {
    enable = true;

    tunnels."vaultwarden" = {
      certificateFile = "/etc/secrets/cloudflared/sapphicco.de.pem";
      ingress."bw.sapphicco.de" = "http://127.0.0.1:8222";
      default = "http_status:404";
    };
  };
}
