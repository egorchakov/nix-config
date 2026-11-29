{
  config,
  lib,
  pkgs,
  inputs,
  profile,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  home.packages = [
    inputs.llm-agents.packages.${system}.hunk
    pkgs.worktrunk-sync
  ];

  programs = {
    git = {
      enable = true;
      maintenance = {
        enable = true;
        repositories = [ "${config.xdg.cacheHome}/nix/tarball-cache-v2" ];
      };
      includes = [
        {
          condition = "gitdir:${config.xdg.cacheHome}/nix/tarball-cache-v2";
          contents.maintenance.strategy = "incremental";
        }
      ];
      settings = {
        user = { inherit (profile.git) email name; };
        push.autoSetupRemote = true;
      };

      lfs.enable = true;
    };

    difftastic = {
      enable = true;
      git = {
        enable = true;
        mode = "both";
      };
    };

    gitui = {
      enable = true;
    };

    lazygit = {
      enable = true;
      settings.os = rec {
        edit = "ms -- {{filename}}";
        editAtLine = "ms +{{line}} -- {{filename}}";
        editAtLineAndWait = editAtLine;
        editInTerminal = true;
        openDirInEditor = "ms -- {{dir}}";
      };
      settings.git.diffRenderers = [
        {
          type = "extDiff";
          command = "${lib.getExe config.programs.difftastic.package} --color=always --background={{colorScheme}} --context={{diffContext}} --width={{width}}";
        }
      ];
    };

    worktrunk = {
      enable = true;
      settings.pre-start = [
        { submodules = "${lib.getExe pkgs.git} submodule update --init --recursive"; }
        { direnv = "${lib.getExe pkgs.nushell} ${./ensure-flake-envrc.nu}"; }
      ];
    };
  };

  xdg.configFile = {
    "hunk/config.toml" = {
      force = true;
      source = (pkgs.formats.toml { }).generate "hunk-config.toml" {
        watch = true;
        transparent_background = true;
        keybindings = {
          "hunk.review.nextFile" = "shift+j";
          "hunk.review.previousFile" = "shift+k";
        };
      };
    };

    "tig/config" = {
      enable = true;
      text = ''
        bind main R !git rebase -i %(commit)^
        bind diff R !git rebase -i %(commit)^
      '';
    };
  };
}
