{
  # Cloudflare WARP (Zero Trust) for reaching the homelab from anywhere
  # through the existing Cloudflare tunnel, without exposing the home IP or
  # forwarding any ports. Split tunnel (only jera and pve), routes and
  # enrollment live in the Zero Trust dashboard; the device profile is
  # "Traffic only" so WARP leaves DNS to blocky.
  #
  # One-time enrollment: warp-cli registration new <team-name>
  # At home, jera and pve are on the LAN: `warp-cli disconnect` avoids the
  # detour through Cloudflare; `warp-cli connect` when away.
  services.cloudflare-warp.enable = true;
}
