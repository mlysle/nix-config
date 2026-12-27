{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./plasma.nix
    ./programs
    ./services
    ./accounts
    ./programs/nvf
  ];

  home.username = "max";
  home.homeDirectory = "/home/max";
  home.stateVersion = "26.05";

  home.sessionVariables = {
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";
    TERMINAL = "kitty";
    # Allow unfree packages in ad-hoc nix commands
    NIXPKGS_ALLOW_UNFREE = "1";
  };

  home.packages = with pkgs; [
    wget
    wl-clipboard
    #yubikey-manager
    #yubikey-personalization
    wineWow64Packages.waylandFull
    strawberry
    appimage-run
    dotnet-sdk_10
    typst
    python3
    claude-code
    cloudflared
    zapzap # WhatsApp (web wrapper; no official Linux client)
  ];

  # Enable SafeEyes
  # services.safeeyes.enable = true;

  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    pinentry.package = pkgs.pinentry-curses;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "firefox.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
      "x-scheme-handler/about" = [ "firefox.desktop" ];
      "x-scheme-handler/unknown" = [ "firefox.desktop" ];
      "application/pdf" = [ "sioyek.desktop" ];
      "x-scheme-handler/mailto" = [ "thunderbird.desktop" ];
      "message/rfc822" = [ "thunderbird.desktop" ];
      # handlers apps registered themselves (kept so `force` below doesn't drop them)
      "x-scheme-handler/claude-cli" = [ "claude-code-url-handler.desktop" ];
      "x-scheme-handler/ror2mm" = [ "amethystmodmanager-ror2mm.desktop" ];
      "x-scheme-handler/gale" = [ "amethystmodmanager-gale.desktop" ];
      "x-scheme-handler/wabbajack" = [ "amethystmodmanager-wabbajack.desktop" ];
      "x-scheme-handler/modl" = [ "amethystmodmanager-modl.desktop" ];
      "x-scheme-handler/nxm" = [ "amethystmodmanager-nxm.desktop" ];
    };
  };
  # apps rewrite this file via xdg-mime, replacing HM's symlink; overwrite it on switch
  xdg.configFile."mimeapps.list".force = true;

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    documents = "${config.home.homeDirectory}/doc";
    download = "${config.home.homeDirectory}/inbox";
    desktop = "${config.home.homeDirectory}/inbox";
    music = "${config.home.homeDirectory}/media/music";
    videos = "${config.home.homeDirectory}/media/vids";
    pictures = "${config.home.homeDirectory}/media/pics";
    projects = "${config.home.homeDirectory}/workshop";
    publicShare = null;
    templates = null;
  };

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [
        "kitty.desktop"
      ];
    };
  };

  programs.ssh = {
    enable = true;
    # HM's old defaults just restate OpenSSH's built-in ones
    enableDefaultConfig = false;
    settings = {
      # Via Cloudflare Access; works from anywhere without WireGuard
      "ssh.lysle.org" = {
        User = "mlysle";
        ProxyCommand = "cloudflared access ssh --hostname %h";
        identityFile = "~/.ssh/ssh_auth_key.pub";
        IdentitiesOnly = "yes";
      };

      # Direct to jera's LAN address (DHCP reservation on the router).
      # LAN-only for now; reachable from anywhere once the WireGuard
      # split tunnel routes 192.168.1.65 through it.
      "jera" = {
        HostName = "192.168.1.65";
        User = "mlysle";
        identityFile = "~/.ssh/ssh_auth_key.pub";
        IdentitiesOnly = "yes";
      };

      # Proxmox host (static IP, outside the DHCP pool). Root login with
      # the YubiKey key. LAN-only unless the WireGuard tunnel routes it.
      "pve" = {
        HostName = "192.168.1.160";
        User = "root";
        identityFile = "~/.ssh/ssh_auth_key.pub";
        IdentitiesOnly = "yes";
      };

      # Reuse one connection per host: later ssh/scp/sshfs start instantly
      # without re-authenticating. Listed last so host blocks win.
      "*" = lib.hm.dag.entryAfter [ "ssh.lysle.org" "jera" "pve" ] {
        ControlMaster = "auto";
        ControlPath = "~/.ssh/cm-%C";
        ControlPersist = "10m";
        # Notice dead connections (sleep, Wi-Fi change) in ~45s instead of hanging
        ServerAliveInterval = 15;
        ServerAliveCountMax = 3;
      };
    };
  };
}
