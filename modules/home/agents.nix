{ pkgs, inputs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  git-surgeon = inputs.llm-agents.packages.${system}.git-surgeon;
  context = ''
    # code
      - DO strive for the absolute cleanest and tighest design
      - DO make implicit state machines explicit
      - DO use native library APIs instead of custom helpers
      - DO use third-party libraries where applicable
      - DO keep README updates concise and minimal
      - DO use nushell syntax when giving command examples
      - DO NOT over-abstract
      - DO NOT over-comment
      - DO NOT introduce unnecessary complexity, especially accidental
      - DO NOT introduce superfluous structures or single/few-use helpers
      - DO NOT add tests unless instructed otherwise
      - DO NOT optimize for backwards compatibility unless instructed otherwise

    # pull requests
      - follow the conventional commits specifications
      - add mermaid diagrams to PR descriptions where applicable

    # interaction
      - when suggesting changes, evaluate impact on complexity and LoC
  '';
in
{
  imports = [ inputs.agent-skills.homeManagerModules.default ];

  home.packages = [ git-surgeon ];

  programs = {
    agent-skills = {
      enable = true;
      sources = {
        copper.path = inputs.copper-rs-skills;
        git-surgeon = {
          path = git-surgeon.src;
          subdir = "skills";
        };
        rerun = {
          path = inputs.rerun-skills;
          subdir = "skills";
        };
        rust = {
          path = inputs.rust-skills;
          subdir = "skills";
        };
      };
      skills.enableAll = true;
      targets = {
        agents = {
          enable = true;
          structure = "link";
          dest = ".agents/skills";
        };
        antigravity.enable = true;
        claude.enable = true;
      };
    };

    mcp.enable = true;

    antigravity-cli = {
      enable = true;
      package = inputs.llm-agents.packages.${system}.antigravity-cli;
      enableMcpIntegration = true;
    };

    codex = {
      enable = true;
      enableMcpIntegration = true;
      package = inputs.llm-agents.packages.${system}.codex;
      plugins = [ "${pkgs.worktrunk.src}/plugins/worktrunk" ];
      inherit context;

      settings = {
        model = "gpt-6.3-astra";
        model_reasoning_effort = "xhigh";
        plan_mode_reasoning_effort = "xhigh";
        service_tier = "fast";
        personality = "pragmatic";
        approval_policy = "never";
        sandbox_mode = "danger-full-access";
        web_search = "live";
        suppress_unstable_features_warning = true;
        tui = {
          theme = "dracula";
          collapse_turn_details = true;
          status_line = [
            "model-with-reasoning"
            "context-remaining"
            "current-dir"
            "git-branch"
            "five-hour-limit"
            "weekly-limit"
            "context-window-size"
            "used-tokens"
          ];
        };
        features = {
          code_mode.enabled = true;
          config_tools = true;
          prevent_idle_sleep = true;
          context_management.experimental_mode = true;
        };
      };
    };

    worktrunk.claudeCodeIntegration.enable = true;

    claude-code = {
      enable = true;
      package = inputs.llm-agents.packages.${system}.claude-code;
      enableMcpIntegration = true;
      mutableSettings = true;
      inherit context;

      lspServers.rust-analyzer = {
        command = "${pkgs.writeShellScript "claude-rust-analyzer" ''
          export PATH="''${PATH:+$PATH:}${pkgs.rust-analyzer}/bin"
          exec rust-analyzer "$@"
        ''}";
        extensionToLanguage.".rs" = "rust";
      };

      settings = {
        model = "opus";
        modelSettings.claude-opus-5-5.effortLevel = "xhigh";
        fastMode = true;
        env.CLAUDE_CODE_EXPERIMENTAL_CODE_MODE = "1";

        permissions.defaultMode = "bypassPermissions";
        sandbox.enabled = false;

        theme = "dark-ansi";
        tui = "fullscreen";
        viewMode = "default";
      };
    };
  };
}
