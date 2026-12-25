{ pkgs, ... }: {
  programs.gamemode.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.systemPackages = with pkgs; [
    # limo
    amethyst-mod-manager
    (pkgs.writeShellScriptBin "unityhub-scaled" ''
      export GDK_SCALE=2
      exec ${unityhub}/bin/unityhub "$@"
    '')
  ];

  hardware.bluetooth = {
    enable = true;
    settings = {
      General = {
        Privacy = "device";
        JustWorksRepairing = "always";
        Class = "0x000100";
        FastConnectable = true;
      };
    };
  };

  hardware.xpadneo.enable = true;
}
