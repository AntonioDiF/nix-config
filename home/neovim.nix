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
    ];

    plugins = {
      telescope.enable = true;

      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
        folding.enable = true;

        grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
          bash
          c
          go
          json
          lua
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
