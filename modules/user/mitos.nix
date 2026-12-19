# Mitos editor (`ms`), a fork of helix. This mirrors the helix configuration
# in helix.nix. Mitos rejects unknown editor settings, so the names below
# follow the mitos reference:
# https://github.com/mitos-editor/mitos/blob/main/book/src/configuration.md
{
  pkgs,
  inputs,
  ...
}:
let
  toml = pkgs.formats.toml { };

  # Space-i menu for the agent commands from the `agents` branch of the mitos
  # fork (see the mitos input in flake.nix). Normal and select mode share it.
  agentKeys = {
    label = "Agent";
    i = {
      label = "Send to agent";
      command = ":agent-send";
    };
    s = {
      label = "Select agent";
      command = ":agent-select";
    };
    a = {
      label = "Approve agent connection";
      command = ":agent-approve";
    };
  };
in
{
  config = {
    home.packages = [
      inputs.mitos.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    # `hx` opens mitos in interactive zsh. Helix stays installed, so run
    # `command hx` (or `\hx`) to open helix.
    programs.zsh.shellAliases.hx = "ms";

    xdg.configFile = {
      # The helix theme file also works in mitos, which bundles catppuccin_frappe.
      "mitos/themes/catppuccin_transparent.toml".source =
        ../../config/helix/themes/catppuccin_transparent.toml;

      "mitos/config.toml".source = toml.generate "mitos-config.toml" {
        theme = "catppuccin_transparent";
        editor = {
          border-style = "rounded";

          completion = {
            trigger-delay = 100;
            replace = true;
          };

          files.save = {
            trim-trailing-whitespace = true;
            trim-final-newlines = true;
          };

          files.auto-save = {
            after-delay.enable = true;
          };

          lsp.inlay-hints.enable = true;

          indent-guides = {
            render = true;
            character = "┊";
            skip-levels = 1;
          };

          statusline = {
            mode.normal = "NORMAL";
            mode.insert = "INSERT";
            mode.select = "SELECT";
          };

          soft-wrap = {
            enable = true;
          };
        };

        keys.normal = {
          esc = [
            "collapse_selection"
            "keep_primary_selection"
          ];
          space.i = agentKeys;
        };

        keys.select.space.i = agentKeys;

        # Applies to every picker (file, buffer, git, file explorer, and others).
        keys.picker = {
          C-j = "move_down";
          C-k = "move_up";
          C-f = "preview_scroll_down";
          C-b = "preview_scroll_up";
        };

        # C-c removes the selected item and keeps the picker open. This
        # replaces the default C-c = "cancel" in these pickers, so use esc to
        # close them.
        keys.buffer-picker = {
          C-c = "close_buffer";
        };
        keys.quicklist-picker = {
          C-c = "remove_entry";
        };

        # Completion and code action menus.
        keys.menu = {
          C-j = "move_down";
          C-k = "move_up";
        };
      };

      "mitos/languages.toml".source = toml.generate "mitos-languages.toml" {
        language = [
          {
            name = "go";
            auto-format = true;
            formatter.command = "goimports";
            language-servers = [
              "gopls"
              "golangci-lint-lsp"
            ];
          }
          {
            # uv tool install ty
            # uv tool install ruff
            name = "python";
            auto-format = true;
            language-servers = [
              "ty"
              "ruff"
            ];
          }
          {
            name = "nix";
            auto-format = true;
            formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
          }
        ];

        language-server.rust-analyzer.config.check.command = "clippy";

        # https://golangci-lint.run/welcome/install/#local-installation
        # https://github.com/golang/vscode-go/issues/3732#issuecomment-2758960259
        language-server.golangci-lint-lsp.config.command = [
          "golangci-lint"
          "run"
          "--output.json.path=stdout"
          "--show-stats=false"
          "--issues-exit-code=1"
        ];

        language-server.pyright.config.python.analysis.typeCheckingMode = "basic";
      };

      # Turns on the agent features of the `agents` branch.
      "mitos/agents.toml".source = toml.generate "mitos-agents.toml" {
        enabled = true;
      };

      "mitos/ignore".text = ''
        !.github/
        .github/styles
        !.gitignore
        !.gitattributes
        !.codex/
        !.claude/
        !.mcp.json
      '';
    };
  };
}
