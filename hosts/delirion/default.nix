{
  ...
}:

{
  networking.hostName = "delirion";
  system.stateVersion = "25.11";

  programs.captive-browser = {
    interface = "wlp2s0";
    bindInterface = true;
  };

  programs.steam.enable = true;

  imports = [
    ../common.nix
    ../../machines/thinkpad-e14/hardware-configuration.nix
    ../../modules/nixos
    ../../modules/nixos/warp.nix
  ];
}
