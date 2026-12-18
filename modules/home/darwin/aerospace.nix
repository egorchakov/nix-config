{ config, lib, ... }:
let
  primaryMonitors = [
    "^PHL 346B1C$"
    "^DELL U2422H$"
    "^BenQ RD320U$"
    "built-in"
  ];

  secondaryMonitors = [
    "^PHL 346B1C$"
    "^BenQ RD320U$"
    "built-in"
  ];

  workspaces = lib.genAttrs' (lib.range 1 10) (
    n:
    lib.nameValuePair (toString n) (
      if n <= 2 then
        primaryMonitors
      else if n <= 6 then
        secondaryMonitors
      else
        [ "built-in" ]
    )
  );

  workspaceBindings = lib.concatMapAttrs (
    workspace: _:
    let
      key = if workspace == "10" then "0" else workspace;
    in
    {
      "alt-${key}" = "workspace ${workspace}";
      "alt-shift-${key}" = "move-node-to-workspace ${workspace}";
    }
  ) workspaces;
in
{
  programs.aerospace = {
    enable = true;
    launchd.enable = true;
    settings = {
      mode.main.binding = workspaceBindings // {
        alt-enter = "exec-and-forget open -n -a ${config.programs.ghostty.package}/Applications/Ghostty.app";
        alt-o = "exec-and-forget open -n -b com.google.Chrome";
        alt-q = "close --quit-if-last-window";
        alt-slash = "layout tiles horizontal vertical";
        alt-comma = "layout accordion horizontal vertical";
        alt-h = "focus --boundaries all-monitors-outer-frame --boundaries-action stop left";
        alt-j = "focus --boundaries all-monitors-outer-frame --boundaries-action stop down";
        alt-k = "focus --boundaries all-monitors-outer-frame --boundaries-action stop up";
        alt-l = "focus --boundaries all-monitors-outer-frame --boundaries-action stop right";
        alt-shift-h = "move left";
        alt-shift-j = "move down";
        alt-shift-k = "move up";
        alt-shift-l = "move right";
        alt-shift-minus = "resize smart -50";
        alt-shift-equal = "resize smart +50";
        alt-tab = "workspace-back-and-forth";
        alt-shift-tab = "move-workspace-to-monitor --wrap-around next";
        alt-shift-semicolon = "mode service";
      };
      mode.service.binding = {
        esc = [
          "reload-config"
          "mode main"
        ];
        r = [
          "flatten-workspace-tree"
          "mode main"
        ];
        f = [
          "layout floating tiling"
          "mode main"
        ];
        backspace = [
          "close-all-windows-but-current"
          "mode main"
        ];
        alt-shift-h = [
          "join-with left"
          "mode main"
        ];
        alt-shift-j = [
          "join-with down"
          "mode main"
        ];
        alt-shift-k = [
          "join-with up"
          "mode main"
        ];
        alt-shift-l = [
          "join-with right"
          "mode main"
        ];
      };
      workspace-to-monitor-force-assignment = workspaces;
      on-window-detected = [
        {
          "if".app-id = "com.tinyspeck.slackmacgap";
          run = [ "move-node-to-workspace 9" ];
        }
        {
          "if".app-id = "com.spotify.client";
          run = [ "move-node-to-workspace 10" ];
        }
      ];
    };
  };
}
