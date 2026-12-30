# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.metroid-ripped-worlds-demo;
in
{
  options.programs.metroid-ripped-worlds-demo = {
    enable = lib.mkEnableOption "Metroid: Ripped Worlds (first version) (2005), with Wine. The game itself is added afterwards, with `metroid-ripped-worlds-demo install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/MetroidRippedWorldsDemo";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/metroid-ripped-worlds-demo.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.metroid-ripped-worlds-demo) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
