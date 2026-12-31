{pkgs, ...}: {
  networking.firewall.allowedTCPPorts = [
    5432
  ];
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_19;

    enableTCPIP = true;
    authentication = ''
      host  all  all  0.0.0.0/0  scram-sha-256
      host  all  all  ::/0       scram-sha-256
    '';

    ensureDatabases = ["sapphiccode"];
    ensureUsers = [
      {
        name = "sapphiccode";
        ensureClauses = {
          login = true;
          superuser = true;
        };
      }
    ];
  };
}
