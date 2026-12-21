{ nixvim, nixpkgs, pkgs, ... }: {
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

    opts = {
      number = true;
      relativenumber = true;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      termguicolors = true;
      signcolumn = "yes";
      updatetime = 250;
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
    ];

    plugins = {
      telescope.enable = true;

      treesitter = {
        enable = true;
        settings.highlight.enable = true;
      };

      lualine.enable = true;
      web-devicons.enable = true;
      lz-n.enable = true;
    };

    lsp = {
      servers = {
        nil_ls.enable = true;
        lua_ls.enable = true;
      };
    };
  };
}
