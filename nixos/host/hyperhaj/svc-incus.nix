{
  config,
  pkgs,
  ...
}: {
  # Block incus until ZFS is unlocked
  boot.zfs.requestEncryptionCredentials = false;
  systemd = {
    services.zfs-key-hyperhaj-incus = {
      unitConfig = {
        Description = "Wait for ZFS dataset hyperhaj/incus to be unlocked";
        After = ["zfs-import.target" "sshd.service"];
        Before = ["zfs-key-hyperhaj-incus.target"];
      };
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        TimeoutSec = "infinity";
      };
      script = ''
        #!${pkgs.bash}/bin/bash
        while [ "''$(${config.boot.zfs.package}/bin/zfs get -H -o value keystatus hyperhaj/incus)" != "available" ];
          do sleep 1;
        done
        echo "Detected unlock."
      '';
    };

    targets.zfs-key-hyperhaj-incus.unitConfig = {
      Description = "ZFS dataset hyperhaj/incus is unlocked";
      Requires = ["zfs-key-hyperhaj-incus.service"];
      After = ["zfs-key-hyperhaj-incus.service"];
    };

    # Incus hairpin
    services.udev.extraRules = ''
      # Enable hairpin mode when a new tap interface is added to any incusbr* bridge
      SUBSYSTEM=="net", ACTION=="add", KERNEL=="tap*", RUN+="${pkgs.writeShellScript "enable-hairpin" ''
        sleep 0.5
        bridge=$(basename $(readlink /sys/class/net/$1/brport/bridge 2>/dev/null) 2>/dev/null)
        if [[ $bridge == incusbr* ]]; then
          echo 1 > /sys/class/net/$1/brport/hairpin_mode
        fi
      ''} %k"
    '';

    # Incus itself
    services.incus = {
      unitConfig = {
        Requires = ["zfs-key-hyperhaj-incus.target"];
        After = ["zfs-key-hyperhaj-incus.target"];
      };
      restartTriggers = [config.networking.nftables.ruleset];
      stopIfChanged = false; # otherwise VMs will reboot
    };
  };
}
