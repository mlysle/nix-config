{ lib, ... }:

{
  # Captive portal login: a separate Chromium whose DNS goes to the server
  # the Wi-Fi handed out, instead of through blocky.
  programs.captive-browser = {
    enable = true;
    # Hosts that set `interface` should also turn this on.
    bindInterface = lib.mkDefault false;
  };

  services.blocky = {
    enable = true;
    settings = {
      ports = {
        dns = 53;
        https = 443;
      };
      # UW split DNS: internal resolver only answers on campus; blocky races
      # these in parallel, so off campus Cloudflare answers instead.
      conditional.mapping."uwyo.edu" = "10.35.60.8,https://one.one.one.one/dns-query";
      upstreams.groups.default = [
        "https://one.one.one.one/dns-query" # Using Cloudflare's DNS over HTTPS server for resolving queries.
      ];
      # For initially solving DoH/DoT Requests when no system Resolver is available.
      bootstrapDns = [
        {
          upstream = "https://one.one.one.one/dns-query";
          ips = [
            "1.1.1.1"
            "1.0.0.1"
          ];
        }
      ];
      #Enable blocking of certain domains.
      blocking = {
        # Fail closed: if a list can't be loaded, blocky refuses to start
        # (no DNS at all) instead of running with empty lists.
        loading.strategy = "failOnError";
        denylists = {
          news = [ "https://raw.githubusercontent.com/mlysle/news-blocklist/refs/heads/main/news.txt" ];
          bad_stuff = [
            "https://raw.githubusercontent.com/StevenBlack/hosts/master/alternates/gambling-porn/hosts"
          ];
        };
        #Configure what block categories are used
        clientGroupsBlock = {
          default = [
            "bad_stuff"
            "news"
          ];
        };
      };
    };
  };
  # With failOnError, blocky fails if lists can't download at boot (network
  # not up yet). Keep retrying instead of giving up after 5 quick restarts.
  systemd.services.blocky = {
    after = [ "network-online.target" ];
    startLimitIntervalSec = 0;
    serviceConfig.RestartSec = "10s";
  };

  # Use Blocky!
  networking.nameservers = [ "127.0.0.1" ];

  # No changing DNS!
  networking.networkmanager.dns = "none";

  networking.firewall.enable = true;
  networking.nftables.enable = true;

  networking.nftables.tables.blocky-guard = {
    family = "inet";
    content = ''
      chain output {
        type filter hook output priority filter - 10; policy accept;

        # Allow DNS to Blocky (IPv4)
        ip daddr 127.0.0.1 udp dport 53 accept
        ip daddr 127.0.0.1 tcp dport 53 accept

        # Allow DNS to Blocky (IPv6)
        ip6 daddr ::1 udp dport 53 accept
        ip6 daddr ::1 tcp dport 53 accept

        # Allow DNS to UWYO
        ip daddr 10.35.60.8 udp dport 53 accept
        ip daddr 10.35.60.8 tcp dport 53 accept

        # Allow DNS on private range (for captive portals)
        ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } udp dport 53 accept
        ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } tcp dport 53 accept

        # Block all other DNS
        udp dport 53 drop
        tcp dport 53 drop

        # Block DNS-over-TLS
        tcp dport 853 drop
        udp dport 853 drop
      }
    '';
  };
}
