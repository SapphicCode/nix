{...}: {
  networking.firewall.allowedTCPPorts = [
    8428
    2003
    4242
  ];
  networking.firewall.allowedUDPPorts = [
    8089
  ];
  services.victoriametrics = {
    enable = true;
    extraOptions = [
      "-retentionPeriod=100y"
      "-memory.allowedPercent=25"
      "-influxListenAddr=:8089"
      "-graphiteListenAddr=:2003"
      "-opentsdbListenAddr=:4242"
      "-promscrape.config=/etc/victoriametrics/promscrape.yaml"
    ];
  };
}
