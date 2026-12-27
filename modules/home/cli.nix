{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  iets = inputs.iets.packages.${system}.default;
  determinateNix = inputs.determinate.inputs.nix.packages.${system}.default;
in
{
  imports = [ inputs.nix-index-database.homeModules.default ];

  nix = {
    package = determinateNix;
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  home = {
    packages = with pkgs; [
      tig
      just
      dust
      rsync
      ouch
      duckdb
      chafa
      rom
      inputs.inshellah.packages.${system}.default
      iets
      (inputs.iets.lib.mkClassic pkgs iets determinateNix)
    ];

    file.".duckdbrc".text = ''
      .startup_text none
      SET autoinstall_known_extensions = true;
      SET autoload_known_extensions = true;
    '';
  };

  programs = {
    bat.enable = true;
    delta.enable = true;
    ripgrep.enable = true;
    zoxide.enable = true;
    uv.enable = true;
    bottom.enable = true;
    htop.enable = true;
    gh = {
      enable = true;
      extensions = [
        (pkgs.gh-stack.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./patches/gh-stack-no-footer.patch ];
          # Upstream tests require the attribution footer.
          doCheck = false;
        }))
      ];
    };
    nix-your-shell.enable = true;
    carapace.enable = true;
    nushell.extraConfig = lib.mkAfter ''
      let carapace = $env.config.completions.external.completer
      $env.config.completions.external.completer = {|place|
          do --ignore-errors $carapace $place | default --empty {
              try { ^inshellah complete ...$place.command | from json }
          }
      }
    '';
    nh = {
      enable = true;
      flake = "${config.home.homeDirectory}/dev/nix-config";
    };
    nix-index-database.comma.enable = true;
    television.enable = true;
    nix-search-tv.enable = true;
    fd.enable = true;

    direnv = {
      enable = true;
      silent = true;
      config = {
        global.warn_timeout = "0";
        whitelist.prefix = [ "${config.home.homeDirectory}/dev/" ];
      };
      nix-direnv.enable = true;
      stdlib = builtins.readFile "${inputs.iets}/nix/direnvrc";
    };

    atuin = {
      enable = true;
      settings = {
        auto_sync = false;
        update_check = false;
        search_mode = "fuzzy";
        search_mode_shell_up_key_binding = "fuzzy";
        inline_height = 10;
        keymap_mode = "vim-insert";
      };
    };

    starship = {
      enable = true;
      settings = {
        format = "$username$hostname$directory$git_branch$git_state$nix_shell$direnv$python\n$character";
        hostname.ssh_only = false;
        nix_shell = {
          heuristic = true;
          format = "via [$symbol$name]($style) ";
          symbol = "󱄅 ";
        };
      };
    };
  };
}
