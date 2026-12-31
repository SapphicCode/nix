{
  pkgs,
  config,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ../../profile/server_x86_64-linux.nix
    ../../module/systemd-networkd-en_dhcp.nix
    ../../module/incus.nix
    ./net-firewall.nix
    ./net-vpn.nix
    ./svc-incus.nix
  ];

  # Hardware > Boot
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    copyKernels = true;

    mirroredBoots = [
      {
        devices = ["nodev"];
        path = "/boot";
      }
      {
        devices = ["nodev"];
        path = "/boot2";
      }
    ];
  };
  fileSystems = {
    "/boot" = {
      device = "/dev/disk/by-partlabel/ESP0";
      fsType = "vfat";
      options = ["fmask=0022" "dmask=0022" "nofail" "x-systemd.device-timeout=5s"];
    };
    "/boot2" = {
      device = "/dev/disk/by-partlabel/ESP1";
      fsType = "vfat";
      options = ["fmask=0022" "dmask=0022" "nofail" "x-systemd.device-timeout=5s"];
    };
  };
  boot.zfs.forceImportRoot = true; # no remote KVM

  # Networking > Identity
  networking.hostName = "hyperhaj";
  networking.hostId = "ef6c5017";

  # Hardware > Memory
  zramSwap.enable = false;
  hardware.ksm.enable = true;

  # Services misc
  services.openssh.ports = [2222];
}
