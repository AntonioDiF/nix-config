{ config, nixvim, nixpkgs, pkgs, ... }: {
  imports = [
    nixvim.homeModules.nixvim
  ];

  programs.nixvim = {
    enable = true;

    # Runtime tools that plugins shell out to:
    extraPackages = with pkgs; [
      ripgrep
      fd
      lazygit
    ];

    # We pin nixvim's nixpkgs via `follows`; state it explicitly to silence
    # nixvim's warning about the follows override.
    nixpkgs.source = nixpkgs;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    globals.mapleader = " ";
    globals.maplocalleader = " ";

    opts = {
      number = true;
      relativenumber = true;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      termguicolors = true;
      signcolumn = "yes";
      updatetime = 250;
      # Keep treesitter folds open on buffer load.
      foldlevel = 99;
    };

    colorschemes.catppuccin = {
      enable = true;
      settings = {
        term_colors = true;
        dim_inactive.enabled = true;
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Find files";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Live grep";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Buffers";
      }
      {
        mode = "n";
        key = "<leader>fh";
        action = "<cmd>Telescope help_tags<cr>";
        options.desc = "Help tags";
      }
      {
        mode = [ "n" "v" ];
        key = ";";
        action = ":";
        options.desc = "Enter command-line mode";
      }
      {
        mode = "n";
        key = "<leader>tc";
        action = "<cmd>TSContextToggle<cr>";
        options.desc = "Toggle treesitter context (sticky header)";
      }
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Neotree toggle<cr>";
        options.desc = "Toggle file explorer";
      }
      {
        mode = "n";
        key = "<leader>ef";
        action = "<cmd>Neotree reveal<cr>";
        options.desc = "Reveal current file in explorer";
      }
      {
        mode = "n";
        key = "<leader>eb";
        action = "<cmd>Neotree buffers<cr>";
        options.desc = "Show buffers in explorer";
      }
      {
        mode = "n";
        key = "<leader>eg";
        action = "<cmd>Neotree git_status<cr>";
        options.desc = "Show git status in explorer";
      }
      {
        mode = "n";
        key = "<leader>gb";
        action = "<cmd>Gitsigns toggle_current_line_blame<cr>";
        options.desc = "Toggle inline git blame";
      }
      {
        mode = "n";
        key = "<leader>gB";
        action = "<cmd>Gitsigns blame<cr>";
        options.desc = "Open full-file git blame";
      }
      {
        mode = "n";
        key = "<leader>gl";
        action = "<cmd>Gitsigns toggle_linehl<cr>";
        options.desc = "Toggle git line highlight";
      }
      {
        mode = "n";
        key = "<leader>gs";
        action = "<cmd>Gitsigns toggle_signs<cr>";
        options.desc = "Toggle git signs in sign column";
      }
      {
        mode = "n";
        key = "<leader>gn";
        action = "<cmd>Gitsigns next_hunk<cr>";
        options.desc = "Next git hunk";
      }
      {
        mode = "n";
        key = "<leader>gN";
        action = "<cmd>Gitsigns prev_hunk<cr>";
        options.desc = "Previous git hunk";
      }
      {
        mode = "n";
        key = "<leader>gp";
        action = "<cmd>Gitsigns preview_hunk<cr>";
        options.desc = "Preview git hunk";
      }
      {
        mode = "n";
        key = "<leader>gS";
        action = "<cmd>Gitsigns stage_hunk<cr>";
        options.desc = "Stage git hunk";
      }
      {
        mode = "n";
        key = "<leader>gr";
        action = "<cmd>Gitsigns reset_hunk<cr>";
        options.desc = "Reset git hunk";
      }
      {
        mode = "n";
        key = "<leader>gd";
        action = "<cmd>Gitsigns diffthis<cr>";
        options.desc = "Diff this file against git index";
      }
    ];

    plugins = {
      friendly-snippets.enable = true;

      blink-cmp = {
        enable = true;
        settings = {
          keymap.preset = "super-tab";
          completion.documentation.auto_show = true;
          signature.enabled = true;
          appearance.nerd_font_variant = "mono";
          sources.default = [ "lsp" "path" "snippets" "buffer" ];
        };
      };

      telescope.enable = true;

      neo-tree = {
        enable = true;
        settings = {
          close_if_last_window = true;
          enable_git_status = true;
          filesystem = {
            hijack_netrw_behavior = "open_default";
            follow_current_file = {
              enabled = true;
              leave_dirs_open = true;
            };
            filtered_items = {
              hide_dotfiles = false;
              hide_gitignored = true;
            };
          };
          window = { width = 30; };
        };
      };

      gitsigns = {
        enable = true;
        settings = {
          signs = {
            add.text = "│";
            change.text = "│";
            delete.text = "_";
            topdelete.text = "‾";
            changedelete.text = "~";
            untracked.text = "┆";
          };
          signcolumn = true;
          current_line_blame = false;
          current_line_blame_opts = {
            virt_text = true;
            virt_text_pos = "eol";
            delay = 300;
          };
          current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>";
          watch_gitdir.follow_files = true;
          update_debounce = 100;
        };
      };

      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
        folding.enable = true;

        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          bash
          c
          cmake
          cpp
          go
          json
          lua
          make
          markdown
          nix
          python
          rust
          toml
          vim
          vimdoc
          yaml
        ];
      };

      treesitter-context = {
        enable = true;
        settings = {
          max_lines = 3;
          multiline_threshold = 1;
        };
      };

      lualine.enable = true;
      web-devicons.enable = true;
      lz-n.enable = true;

      # Provides the default `lsp/<name>.lua` configs that `lsp.servers.*`
      # enables via `vim.lsp.enable()`. Without this, no server attaches.
      lspconfig.enable = true;
    };

    lsp = {
      servers = {
        nil_ls.enable = true;
        lua_ls.enable = true;
        rust_analyzer.enable = true;
        gopls.enable = true;
        clangd.enable = true;
        cmake.enable = true;
      };

      # Buffer-local keymaps, set on LspAttach.
      keymaps = [
        {
          key = "gd";
          lspBufAction = "definition";
          options.desc = "Go to definition";
        }
        {
          key = "gD";
          lspBufAction = "declaration";
          options.desc = "Go to declaration";
        }
        {
          key = "gr";
          lspBufAction = "references";
          options.desc = "Go to references";
        }
        {
          key = "gi";
          lspBufAction = "implementation";
          options.desc = "Go to implementation";
        }
        {
          key = "gt";
          lspBufAction = "type_definition";
          options.desc = "Go to type definition";
        }
        {
          key = "K";
          lspBufAction = "hover";
          options.desc = "Hover documentation";
        }
        {
          key = "<leader>rn";
          lspBufAction = "rename";
          options.desc = "Rename symbol";
        }
        {
          key = "<leader>ca";
          lspBufAction = "code_action";
          options.desc = "Code action";
        }
        {
          key = "<leader>k";
          action = "<cmd>lua vim.diagnostic.jump({ count = -1, float = true })<cr>";
          options.desc = "Previous diagnostic";
        }
        {
          key = "<leader>j";
          action = "<cmd>lua vim.diagnostic.jump({ count = 1, float = true })<cr>";
          options.desc = "Next diagnostic";
        }
        {
          key = "<leader>ls";
          action = "<cmd>LspStart<cr>";
          options.desc = "Start LSP";
        }
        {
          key = "<leader>lx";
          action = "<cmd>LspStop<cr>";
          options.desc = "Stop LSP";
        }
        {
          key = "<leader>lr";
          action = "<cmd>LspRestart<cr>";
          options.desc = "Restart LSP";
        }
      ];
    };
  };
}
