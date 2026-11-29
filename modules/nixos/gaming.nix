{ pkgs, ... }: {
  programs.gamemode.enable = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  environment.systemPackages = with pkgs; [
    # limo
    (pkgs.writeShellScriptBin "unityhub-scaled" ''
      export GDK_SCALE=2
      exec ${unityhub}/bin/unityhub "$@"
    '')
  ];
}
