{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
in
{
  home.stateVersion = "22.05";
  programs.home-manager.enable = true;

  home.username = "aos";
  home.homeDirectory = "/home/aos";

  imports = [
    ./pkgs
    ./config

    ../common/userland.nix
    ../common/theme.nix
  ];

  targets.genericLinux.gpu.enable = false;

  home.packages = with pkgs; [
    spotify
    vesktop
    zoom-us
    slack
    libreoffice
    vlc

    katrain

    # freecad # missing from nixos cache
    # solidcraft # https://github.com/NixOS/nixpkgs/pull/573809
    # prusa-slicer
    # betaflight-configurator

    # vagrant # broken

    et # simple cli pomodoro timer
    nodejs
  ];
}
