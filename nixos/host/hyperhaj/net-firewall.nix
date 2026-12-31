{...}: {
  # Network > Firewall & DNAT
  networking.firewall.enable = false;
  networking.nftables = {
    enable = true;
    ruleset = ''
      table ip nat {
        chain PREROUTING {
          type nat hook prerouting priority dstnat; policy accept;
          ip daddr 37.27.111.226 tcp dport 22 dnat ip to 10.75.0.115:22
          ip daddr 37.27.111.226 tcp dport 80 dnat ip to 10.75.1.170:80
          ip daddr 37.27.111.226 tcp dport 443 dnat ip to 10.75.1.170:443
        }
        chain POSTROUTING {
          type nat hook postrouting priority srcnat; policy accept;
          ip saddr { 10.75.0.0/16 } ip daddr { 10.75.0.0/16 } masquerade
          oifname "wg*" masquerade
          oifname "en*" masquerade
        }
        chain output {
          type nat hook output priority -100; policy accept;

          # enable host to access services in k8s via public IP
          ip daddr 37.27.111.226 tcp dport { 80, 443 } dnat to 10.75.1.170
        }
      }

      table ip filter {
        chain forward {
          type filter hook forward priority filter; policy accept;

          # allow return traffic
          ct state established,related counter accept

          # filter private ranges so Hetzner's security team doesn't go nuclear on us
          oifname "en*" ip daddr {
            10.0.0.0/8,
            172.16.0.0/12,
            192.168.0.0/16,
            100.64.0.0/10
          } counter drop

          # allow DNAT
          iifname "en*" ip daddr 10.75.0.115 tcp dport 22 counter accept
          iifname "en*" ip daddr 10.75.1.170 tcp dport { 80, 443 } counter accept

          # block all other forwarding
          iifname "en*" counter drop
        }
      }
    '';
  };
}
