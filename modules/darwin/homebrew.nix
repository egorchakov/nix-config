{ inputs, profile, ... }: {
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    user = profile.username;
    enable = true;
    enableRosetta = true;
    autoMigrate = true;
  };

  homebrew = {
    enable = true;
    greedyCasks = false;
    brews = [
      "lablup/tap/all-smi"
      "lablup/tap/bssh"
    ];
    casks = [
      "cloudflare-warp"
      "tunnelblick"
      "uhk-agent"
      "display-pilot"
      "zerotier-one"
      "rex-app"
      "telegram"
    ];
    onActivation = {
      cleanup = "uninstall";
      upgrade = true;
      autoUpdate = true;
      extraFlags = [ "--force-cleanup" ];
    };
  };
}
