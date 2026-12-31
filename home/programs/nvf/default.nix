{ pkgs, inputs, ... }:

{
  imports = [
    inputs.nvf.homeModules.default
    inputs.agenix.homeManagerModules.default
    ./keymaps.nix
    ./web.nix
  ];

  programs.nvf = {
    enable = true;
    settings = {
      vim.viAlias = true;
      vim.vimAlias = true;
      vim.clipboard = {
        enable = true;
        providers.wl-copy.enable = true;
        registers = "unnamedplus";
      };
      vim.hideSearchHighlight = true;
      vim.lsp = {
        enable = true;
        formatOnSave = true;
      };
      vim.globals.mapleader = " "; # a literal space; "<Space>" isn't translated here
      vim.formatter.conform-nvim = {
        enable = true;
        presets.nixfmt.enable = true;
        presets.csharpier.enable = true;
        setupOpts = {
          formatters_by_ft = {
            cs = [ "csharpier" ];
            nix = [ "nixfmt" ];
          };
          format_on_save = {
            timeout_ms = 1000;
            lsp_fallback = false; # Prevents the LSP from stepping in if anything goes wrong
          };
        };
      };
      vim.utility = {
        oil-nvim = {
          enable = true;
          gitStatus.enable = true;
        };
        snacks-nvim = {
          enable = true;
          setupOpts = {
            input.enabled = true;
          };
        };
      };
      vim.options = {
        smartindent = true;
        tabstop = 2;
        shiftwidth = 2;
        winborder = "rounded"; # border on all floating windows (K hover, diagnostics, …)
      };
      vim.theme = {
        enable = true;
        name = "catppuccin";
        style = "mocha";
      };
      vim.visuals = {
        rainbow-delimiters.enable = true;
      };
      vim.treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
        textobjects = {
          enable = true;
          setupOpts = {
            select = {
              enable = true;
              lookahead = true;
            };
          };
        };
      };
      vim.languages = {
        enableTreesitter = true;
        # enableFormat = true;
        lua = {
          enable = true;
        };
        nix = {
          enable = true;
          lsp.servers = [ "nixd" ];
          # format.type = ["nixfmt"];
        };
        csharp = {
          enable = true;
          # format.enable = true;
          # format.type = ["csharpier"];
        };
        python = {
          enable = true;
        };
        typst = {
          enable = true;
          extensions = {
            # typst-concealer = false;
            typst-preview-nvim = {
              enable = true;
              setupOpts = {
                invert_colors = "auto";
              };
            };
          };
        };
      };
      vim.notes.neorg = {
        enable = true;
        setupOpts = {
          load = {
            "core.defaults".enable = true;
            "core.journal".config.strategy = "flat";
            "core.dirman".config = {
              workspaces.notes = "~/doc/neorg/notes";
              default_workspace = "notes";
            };
            "core.esupports.metagen".config = {
              author = "Maxwell Lysle";
              type = "auto";
            };
            "core.integrations.treesitter".config = {
              # Parsers come from the nix wrapper (already on tcs language registry),
              #so neorg must not try to manage them.
              configure_parsers = false;
            };
          };
        };
        treesitter.enable = true;
      };

      vim.extraPlugins = with pkgs.vimPlugins; {
        # Reopen files where you left off.
        "lastplace.nvim" = {
          package = pkgs.vimUtils.buildVimPlugin {
            name = "lastplace.nvim";
            src = inputs.lastplace-nvim;
          };
          setup = "require('lastplace').setup({})";
        };
        typstar = {
          package = (
            pkgs.vimUtils.buildVimPlugin {
              name = "typstar";
              src = inputs.typstar;
              buildInputs = with pkgs.vimPlugins; [
                luasnip
                nvim-treesitter-parsers.typst
              ];
            }
          );
          setup = "require('typstar').setup({})";
        };
        "dial.nvim" = {
          package = dial-nvim;
          setup = ''
            local augend = require("dial.augend")
            require("dial.config").augends:register_group{
              default = {
                augend.integer.alias.decimal,
                augend.integer.alias.hex,
                augend.constant.alias.bool,
              },
            }
          '';
        };
      };

      vim.autocomplete.blink-cmp = {
        enable = true;
        mappings = {
          confirm = "<C-y>";
          # next = "<C-n>";
          # previous = "<C-p>";
          scrollDocsDown = "<C-j>";
          scrollDocsUp = "<C-k>";

        };

        setupOpts = {
          # I turned off snippets
          keymap = {
            "<Tab>" = [
              "snippet_forward"
              "fallback"
            ];
            "<S-Tab>" = [
              "snippet_backward"
              "fallback"
            ];
            "<C-n>" = [
              "select_next"
              "fallback"
            ];
            "<C-p>" = [
              "select_prev"
              "fallback"
            ];
          };
          keymap.preset = "super-tab";
          completion.trigger.show_in_snippet = false;
          snippets = {
            preset = "luasnip";
          };
          sources = {
            default = [
              "lsp"
              "path"
              "snippets"
              "buffer"
            ];
            providers = {
              snippets = {
                opts = {
                  show_autosnippets = false;
                };
              };
            };
          };
        };
      };

      vim.autopairs.nvim-autopairs = {
        enable = true;
      };

      vim.diagnostics = {
        enable = true;
        config = {
          signs = true;
          underline = true;
          virtual_text = true; # message at the end of the line
          # virtual_lines would repeat every message on the lines below.
          # Full text of a long message: <C-w>d (or <Space>le).
          virtual_lines = false;
        };
      };

      vim.snippets.luasnip = {
        enable = true;
        providers = [ "friendly-snippets" ];
        setupOpts = {
          enable_autosnippets = true;
          cut_selection_keys = "<Tab>";
        };
      };

      mnw = {
        enable = true;
        extraLuaPackages = ps: [ ps.jsregexp ];
      };
    };
  };
}
