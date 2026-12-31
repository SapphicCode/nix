{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../module/systemd-boot.nix
    ../../module/systemd-networkd-en_dhcp.nix
    ../../profile/server_x86_64-linux.nix
    ../../module/kopia.nix
    ./svc-postgresql.nix
    ./svc-victorialogs.nix
    ./svc-victoriametrics.nix
    ./svc-vaultwarden.nix
  ];

  networking.hostName = "bunker";
  virtualisation.incus.agent.enable = true;
}
