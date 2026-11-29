{
  services.blocky = {
    enable = true;
    settings = {
      ports = {
        dns = 53;
        https = 443;
      };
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
        denylists = {
          news = [ "https://raw.githubusercontent.com/mlysle/news-blocklist/refs/heads/main/news.txt" ];
          bad_stuff = [
            "https://raw.githubusercontent.com/StevenBlack/hosts/master/alternates/gambling-porn/hosts"
            ''
              reddit.com
            ''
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
