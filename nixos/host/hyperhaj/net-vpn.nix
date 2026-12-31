{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    wireguard-tools
  ];

  # set routes for incusbr2
  networking.iproute2 = {
    enable = true;
    rttablesExtraConfig = ''
      200 wgtun
    '';
  };
  networking.wg-quick.interfaces.wg0 = {
    configFile = "/etc/secrets/vpn/fi-hel-fi1.conf";
    # remember to do Table = "off" in the Interface section!
  };
  systemd.services.network-set-up-wgtun = {
    wants = ["wg-quick-wg0.service" "incus.service"];
    after = ["wg-quick-wg0.service" "incus.service"];
    wantedBy = ["multi-user.target"];
    unitConfig.Type = "oneshot";
    script = ''
      ${pkgs.iproute2}/bin/ip rule add iif incusbr2 table wgtun priority 100 || true
      ${pkgs.iproute2}/bin/ip route add default dev wg0 table wgtun || true
    '';
  };
}
