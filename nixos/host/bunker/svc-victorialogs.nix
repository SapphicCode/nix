{...}: {
  networking.firewall.allowedTCPPorts = [
    9428
  ];
  services.victorialogs = {
    enable = true;
    extraOptions = ["-retentionPeriod=100y" "-memory.allowedPercent=25"];
  };
}
