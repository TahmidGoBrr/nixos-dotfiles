{config, ...}: {
  programs.nvf = {
    enable = true;

    settings = {
      vim = {
        viAlias = true;
        vimAlias = true;
        preventJunkFiles = true;
        lineNumberMode = "relNumber";
        clipboard.registers = "unnamedplus";
        undoFile.enable = true;
        opts = {
          showtabline = 0;
          tabstop = 2;
          shiftwidth = 2;
          softtabstop = 2;
          expandtab = true;
          smartindent = true;
          wrap = false;
          foldenable = false;
          foldlevel = 99;
          foldlevelstart = 99;
          cursorline = true;
          termguicolors = true;
          scrolloff = 2;
          sidescrolloff = 8;
          updatetime = 250;
          timeoutlen = 300;
          signcolumn = "yes";
        };
        theme = {
          enable = true;
          name = "gruvbox";
          style = "dark";
        };
        dashboard.alpha.enable = true;
        statusline.lualine = {
          enable = true;
          setupOpts.options.theme = "gruvbox";
          integrations.breadcrumbs = {
            nvim-navic.enable = true;
          };
        };
        visuals = {
          nvim-web-devicons.enable = true;
          nvim-cursorline.enable = true;
          indent-blankline.enable = true;
          rainbow-delimiters.enable = true;
          fidget-nvim.enable = true;
          highlight-undo.enable = true;
        };
        utility = {
          surround.enable = true;
          motion.flash-nvim.enable = true;
          undotree.enable = true;
          outline.aerial-nvim.enable = true;
          grug-far-nvim.enable = true;
          diffview-nvim.enable = true;
        };
        comments.comment-nvim.enable = true;
        notes.todo-comments.enable = true;
        telescope.enable = true;
        autopairs.nvim-autopairs.enable = true;
        autocomplete.blink-cmp = {
          enable = true;
          setupOpts.signature.enabled = true;
        };
        snippets.luasnip.enable = true;
        projects.project-nvim.enable = true;
        filetree.neo-tree.enable = true;
        terminal.toggleterm.enable = true;
        lsp = {
          enable = true;
          formatOnSave = true;
          lspsaga.enable = true;
          trouble.enable = true;
          lightbulb.enable = true;
          servers = {
            nixd = {
              options = {
                nixos.expr = ''(builtins.getFlake "path:.").nixosConfigurations.${config.networking.hostName}.options'';
                "home-manager".expr = ''(builtins.getFlake "path:.").homeConfigurations."tahmid@${config.networking.hostName}".options'';
              };
            };
          };
        };
        treesitter = {
          enable = true;
          fold = false;
          autotagHtml = true;
          textobjects.enable = true;
        };
        languages = {
          enableFormat = true;
          enableTreesitter = true;

          nix = {
            enable = true;
            lsp = {
              enable = true;
              servers = ["nixd"];
            };
            format.type = ["alejandra"];
          };
          python = {
            enable = true;
            format.type = ["black"];
          };
          clang = {
            enable = true;
          };
          rust = {
            enable = true;
          };
          go = {
            enable = true;
          };
          bash = {
            enable = true;
          };
          elixir = {
            enable = true;
          };
          zig = {
            enable = true;
          };
          lua = {
            enable = true;
          };
          haskell = {
            enable = true;
          };
          kotlin.enable = true;
          scala.enable = true;
          qml.enable = true;
          markdown.enable = true;
          html.enable = true;
          css.enable = true;
          json.enable = true;
          sql.enable = true;
        };
        debugger.nvim-dap = {
          enable = true;
          ui.enable = true;
        };
        binds = {
          whichKey.enable = true;
        };
        globals = {
          mapleader = " ";
          maplocalleader = ",";
        };
        keymaps = [
          {
            key = "<C-h>";
            action = "<C-w>h";
            mode = "n";
            desc = "Focus Left Window";
          }
          {
            key = "<C-j>";
            action = "<C-w>j";
            mode = "n";
            desc = "Focus Down Window";
          }
          {
            key = "<C-k>";
            action = "<C-w>k";
            mode = "n";
            desc = "Focus Up Window";
          }
          {
            key = "<C-l>";
            action = "<C-w>l";
            mode = "n";
            desc = "Focus Right Window";
          }
          {
            key = "<Shift-h>";
            action = ":BufferLineCyclePrev<CR>";
            mode = "n";
            desc = "Previous Buffer";
          }
          {
            key = "<Shift-l>";
            action = ":BufferLineCycleNext<CR>";
            mode = "n";
            desc = "Next Buffer";
          }
          {
            key = "<leader>.";
            action = ":Telescope current_buffer_fuzzy_find<CR>";
            mode = "n";
            desc = "Search Buffer";
          }
          {
            key = "<leader>:";
            action = ":Telescope commands<CR>";
            mode = "n";
            desc = "Commands";
          }
          {
            key = "<leader>bb";
            action = ":Telescope buffers<CR>";
            mode = "n";
            desc = "Switch Buffer";
          }
          {
            key = "<leader>bl";
            action = ":Telescope buffers<CR>";
            mode = "n";
            desc = "Buffer Menu";
          }
          {
            key = "<leader>bk";
            action = ":bdelete<CR>";
            mode = "n";
            desc = "Kill Buffer";
          }
          {
            key = "<leader>bd";
            action = ":Alpha<CR>";
            mode = "n";
            desc = "Open Dashboard";
          }
          {
            key = "<leader>ff";
            action = ":Telescope find_files<CR>";
            mode = "n";
            desc = "Find File";
          }
          {
            key = "<leader>fr";
            action = ":Telescope oldfiles<CR>";
            mode = "n";
            desc = "Recent Files";
          }
          {
            key = "<leader>pp";
            action = ":Telescope projects<CR>";
            mode = "n";
            desc = "Switch Project";
          }
          {
            key = "<leader>pf";
            action = ":Telescope find_files<CR>";
            mode = "n";
            desc = "Find Project File";
          }
          {
            key = "<leader>ps";
            action = ":Telescope live_grep<CR>";
            mode = "n";
            desc = "Search Project";
          }
          {
            key = "<leader>ca";
            action = ":LspSaga code_action<CR>";
            mode = "n";
            desc = "Code Action";
          }
          {
            key = "<leader>cc";
            action = "gcc";
            mode = "n";
            desc = "Comment/Uncomment Line";
          }
          {
            key = "<leader>cd";
            action = ":LspSaga goto_definition<CR>";
            mode = "n";
            desc = "Jump to Definition";
          }
          {
            key = "<leader>ce";
            action = ":Trouble diagnostics toggle<CR>";
            mode = "n";
            desc = "Diagnostics";
          }
          {
            key = "<leader>cf";
            action = "lua vim.lsp.buf.format()";
            mode = "n";
            desc = "Format Buffer";
          }
          {
            key = "<leader>cl";
            action = ":Telescope current_buffer_fuzzy_find<CR>";
            mode = "n";
            desc = "Go to Line / Search Buffer";
          }
          {
            key = "<leader>cr";
            action = ":LspSaga rename<CR>";
            mode = "n";
            desc = "Rename Symbol";
          }
          {
            key = "<leader>dt";
            action = ":Neotree toggle<CR>";
            mode = "n";
            desc = "Toggle File Tree";
          }
          {
            key = "<leader>do";
            action = ":Neotree reveal<CR>";
            mode = "n";
            desc = "Reveal File in Tree";
          }
          {
            key = "<leader>dd";
            action = ":Telescope find_files<CR>";
            mode = "n";
            desc = "Directory Search";
          }
          {
            key = "<leader>otg";
            action = ":ToggleTerm<CR>";
            mode = "n";
            desc = "Toggle Terminal";
          }
          {
            key = "<leader>otc";
            action = ":make<CR>";
            mode = "n";
            desc = "Run Compiler Command";
          }
          {
            key = "<leader>wc";
            action = "<C-w>c";
            mode = "n";
            desc = "Close Window";
          }
          {
            key = "<leader>ws";
            action = "<C-w>s";
            mode = "n";
            desc = "Split Horizontally";
          }
          {
            key = "<leader>wv";
            action = "<C-w>v";
            mode = "n";
            desc = "Split Vertically";
          }
          {
            key = "<leader>ww";
            action = "<C-w>w";
            mode = "n";
            desc = "Switch Window";
          }
          {
            key = "<leader>yd";
            action = ":DapContinue<CR>";
            mode = "n";
            desc = "Debugger Start/Continue";
          }
          {
            key = "<leader>ye";
            action = "v";
            mode = "n";
            desc = "Expand Selection";
          }
          {
            key = "<leader>yy";
            action = ":Telescope registers<CR>";
            mode = "n";
            desc = "Paste from Clipboard / Registers";
          }
          {
            key = "<leader>yu";
            action = ":UndotreeToggle<CR>";
            mode = "n";
            desc = "Toggle Undo History Tree";
          }
          {
            key = "<leader>yo";
            action = ":AerialToggle<CR>";
            mode = "n";
            desc = "Toggle Code Outline";
          }
          {
            key = "<leader>yf";
            action = ":GrugFar<CR>";
            mode = "n";
            desc = "Project Search & Replace";
          }
          {
            key = "<leader>yt";
            action = ":TodoTelescope<CR>";
            mode = "n";
            desc = "Find TODO Comments";
          }
          {
            key = "<leader>yh";
            action = ":Telescope keymaps<CR>";
            mode = "n";
            desc = "Describe Keymaps / Commands";
          }
        ];
      };
    };
  };
}
