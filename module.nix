{ overlay }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.mantle;
in
{
  options.programs.mantle = {
    enable = lib.mkEnableOption "Mantle, a desktop application for controlling LIFX smart lights";

    package = lib.mkPackageOption (pkgs // overlay pkgs pkgs) "mantle" { };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    networking.firewall.allowedUDPPorts = [ 56700 ];
  };
}
