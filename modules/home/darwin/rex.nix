{
  deployHosts,
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cli = lib.getExe inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.default;
  script = ./rex-agent-watch.lua;
  servers = lib.mapAttrs (host: _: "https://rex-${host}.tail50f327.ts.net") deployHosts;
  endpoints = servers // {
    delta-devcar-v2 = "http://delta-devcar-v2:7297";
  };
in
{
  imports = [ inputs.rex.homeManagerModules.default ];

  programs.rex = {
    enable = true;
    package = null;
    config = lib.concatLines (
      lib.mapAttrsToList (
        label: endpoint: "rex.host ${lib.generators.toLua { } { inherit label endpoint; }}"
      ) endpoints
    );
  };

  launchd.agents.rex-agent-watch = {
    enable = true;
    config = {
      ProgramArguments = [
        cli
        "--autostart=false"
        "do"
        "--all"
        "${script}"
        "--args"
        (builtins.toJSON { inherit cli script servers; })
      ];
      KeepAlive = true;
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/rex-agent-watch.log";
    };
  };
}
