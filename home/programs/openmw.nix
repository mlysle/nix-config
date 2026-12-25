{ pkgs, ... } :

{
  home.packages = [ (pkgs.callPackage ../../pkgs/openmw-xbox.nix { }) ];
}
