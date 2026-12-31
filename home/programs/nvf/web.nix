{ pkgs, lib, inputs, ... }:

# Web development (JavaScript / TypeScript / React / Electron).
# Toolchain: Prettier + ESLint, typescript-language-server.
let
  inherit (lib.generators) mkLuaInline;

  # Filetypes Prettier handles in a web project.
  prettierFts = [
    "javascript"
    "javascriptreact"
    "typescript"
    "typescriptreact"
    "css"
    "scss"
    "html"
    "json"
    "jsonc"
    "yaml"
    "markdown"
  ];

  nvim-eslint = pkgs.vimUtils.buildVimPlugin {
    pname = "nvim-eslint";
    version = inputs.nvim-eslint.shortRev or "unstable";
    src = inputs.nvim-eslint;
  };
in
{
  programs.nvf.settings.vim = {
    languages = {
      typescript = {
        enable = true; # .js / .ts
        lsp.servers = [ "typescript-language-server" ];
        extensions.ts-error-translator.enable = true;
      };
      tsx.enable = true; # .jsx / .tsx
      css.enable = true;
      html.enable = true;
      json.enable = true;
    };

    # Auto-close and auto-rename paired JSX/HTML tags.
    treesitter.autotagHtml = true;

    # ── Formatting: Prettier ────────────────────────────────────────────
    # Formatting is wired up by hand (languages.*.format stays off, as with
    # nix/cs) so that:
    #  * the project's own node_modules prettier is used (same version and
    #    plugins as CI/teammates), falling back to the nix one;
    #  * prettier only runs when the project has a prettier config
    #    (.prettierrc*, prettier.config.*, or a "prettier" key in package.json).
    formatter.conform-nvim = {
      presets.prettier.enable = true;
      setupOpts = {
        formatters_by_ft = lib.genAttrs prettierFts (_: [ "prettier" ]);
        formatters.prettier = {
          require_cwd = true;
          command = lib.mkForce (mkLuaInline ''
            function(self, ctx)
              local found = vim.fs.find("node_modules/.bin/prettier", {
                upward = true, path = ctx.dirname, type = "file",
              })[1]
              return found or "${lib.getExe pkgs.prettier}"
            end
          '');
        };
      };
    };

    # ── Linting: ESLint (language server, via nvim-eslint) ─────────────
    # Runs VS Code's ESLint language server (bundled in the plugin) through
    # Neovim's native LSP client. Diagnostics update as you type, and ESLint
    # quick fixes show up in code actions (gra). The project must have
    # eslint in its node_modules. The server runs on whatever `node` is on
    # PATH: a devshell's if nvim was started inside one, otherwise the
    # user-level nodejs from home/default.nix.
    extraPlugins.nvim-eslint = {
      package = nvim-eslint;
      setup = ''require("nvim-eslint").setup({})'';
    };

    # ── Extras ──────────────────────────────────────────────────────────
    utility.snacks-nvim.setupOpts.picker.enabled = true;

    git.gitsigns.enable = true;

    ui.nvim-highlight-colors = {
      enable = true;
      setupOpts.render = "virtual";
    };

    keymaps =
      let
        pick = key: picker: desc: {
          inherit key desc;
          mode = "n";
          silent = true;
          lua = true;
          action = "function() Snacks.picker.${picker}() end";
        };
      in
      [
        (pick "<leader>ff" "files" "Find files")
        (pick "<leader>fg" "grep" "Grep project")
        (pick "<leader>fb" "buffers" "Buffers")
        (pick "<leader>fr" "recent" "Recent files")
        (pick "<leader>fw" "grep_word" "Grep word under cursor")
        (pick "<leader>fd" "diagnostics" "Diagnostics")
        (pick "<leader>fs" "lsp_symbols" "Document symbols")
        (pick "<leader>fS" "lsp_workspace_symbols" "Workspace symbols")
        (pick "<leader>f/" "resume" "Resume last picker")
      ];
  };
}
