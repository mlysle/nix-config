{ ...} :

{
  programs.bash = {
    enable = true;
    shellAliases = {
      btw = "echo btw I use nixOS";      
      nrs = "sudo nixos-rebuild switch --flake ~/nix-config";
    };
    initExtra = ''
      export GPG_TTY=$(tty)
      gpg-connect-agent updatestartuptty /bye > /dev/null

      # Nudge: use `nix shell nixpkgs#pkg` instead of `nix-shell -p pkg`.
      # Bypass with `command nix-shell -p ...` when you really want it.
      nix-shell() {
        local arg in_pkgs=0 has_p=0 suggestion=""
        for arg in "$@"; do
          case "$arg" in
            -p|--packages) in_pkgs=1; has_p=1 ;;
            -*) in_pkgs=0 ;;
            *) [ "$in_pkgs" = 1 ] && suggestion="$suggestion nixpkgs#$arg" ;;
          esac
        done
        if [ "$has_p" = 1 ]; then
          echo "Try the new CLI instead:  nix shell$suggestion" >&2
          echo "(Need a build env with gcc/make? Use: command nix-shell $*)" >&2
          return 1
        fi
        command nix-shell "$@"
      }
    '';
  };
}
