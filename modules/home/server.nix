{
  config,
  deployHosts,
  hostname,
  lib,
  inputs,
  ...
}:
{
  imports = [
    ./default.nix
    ./linux.nix
    inputs.rex.homeManagerModules.default
  ];

  services.rex = {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "rex-${hostname}";
    };
  }
  // lib.optionalAttrs (hostname == "delta-devcar-v2") {
    extraListen = [ "http://${deployHosts.${hostname}.address.zerotier}:7297" ];
    allowAnonymous = true;
  };

  home.file = lib.genAttrs' [ "config.nu" "env.nu" "plugin.msgpackz" ] (
    name: lib.nameValuePair "${config.programs.nushell.configDir}/${name}" { force = true; }
  );

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };

  systemd.user.services.rex.Unit.X-SwitchMethod = "restart";
}
