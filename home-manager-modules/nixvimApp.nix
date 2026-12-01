{
  #inputs,
  pkgs,
  lib,
  config,
  #system,
  ...
}:
let
  cfg = config.nixvimApp;
in
#let
#libtexprintf = inputs.libtexprintf;
#in
{
  options = {
    # Option declarations.
    # Declare what settings a user of this module can set.
    # Usually this includes a global "enable" option which defaults to false.
    nixvimApp.enable = lib.mkEnableOption "Add nixvim as editor";
  };

  config = lib.mkIf cfg.enable {
    # Option definitions.
    # Define what other settings, services and resources should be active.
    # Usually these depend on whether a user of this module chose to "enable" it
    # using the "option" above.
    # Options for modules imported in "imports" can be set here.
    home.packages = [
      # For nixvim
      #pkgs.alejandra
      pkgs.gcc # For Neorg
      pkgs.python314Packages.pylatexenc
      pkgs.ghostscript
      pkgs.sqlite
      pkgs.shellcheck
      pkgs.isort
      #libtexprintf
      pkgs.ripgrep
      pkgs.fd
      pkgs.lazygit
      pkgs.shfmt
      #pkgs.hadolint
    ];
    programs.nixvim = {
      enable = true;

      # All keyboard shortcuts
      #keymaps = [
      #  {
      #    action = {
      #      __raw = ''
      #        function(_)
      #            vim.diagnostic.open_float()
      #        end
      #      '';
      #    };
      #    key = "<leader>do";
      #    mode = [
      #      "n"
      #      "v"
      #    ];
      #    options = {
      #      #silent = true;
      #      desc = "Opens a floating diagnostic";
      #    };
      #  }
      #];
      diagnostic.settings = {
        virtual_lines = {
          current_line = true;
        };
        virtual_text = false;
      };

      globals = {
        # Disable useless providers
        loaded_ruby_provider = 0; # Ruby
        loaded_perl_provider = 0; # Perl
        loaded_python_provider = 0; # Python 2
        globals.mapleader = "<Space>"; # Sets the leader key to comma
      };

      clipboard = {
        # Use system clipboard
        register = "unnamedplus";

        providers.wl-copy.enable = true;
      };

      opts = {
        updatetime = 100; # Faster completion

        # Line numbers
        relativenumber = false; # Relative line numbers
        number = true; # Display the absolute line number of the current line
        hidden = true; # Keep closed buffer open in the background
        mouse = "a"; # Enable mouse control
        mousemodel = "extend"; # Mouse right-click extends the current selection
        splitbelow = true; # A new window is put below the current one
        splitright = true; # A new window is put right of the current one

        swapfile = false; # Disable the swap file
        modeline = true; # Tags such as 'vim:ft=sh'
        modelines = 100; # Sets the type of modelines
        undofile = true; # Automatically save and restore undo history
        incsearch = true; # Incremental search: show match for partly typed search command
        inccommand = "split"; # Search and replace: preview changes in quickfix list
        ignorecase = true; # When the search query is lower-case, match both lower and upper-case
        #   patterns
        smartcase = true; # Override the 'ignorecase' option if the search pattern contains upper
        #   case characters
        scrolloff = 8; # Number of screen lines to show around the cursor
        cursorline = false; # Highlight the screen line of the cursor
        cursorcolumn = false; # Highlight the screen column of the cursor
        signcolumn = "yes"; # Whether to show the signcolumn
        laststatus = 3; # When to use a status line for the last window
        fileencoding = "utf-8"; # File-content encoding for the current buffer
        termguicolors = true; # Enables 24-bit RGB color in the |TUI|
        spell = false; # Highlight spelling mistakes (local to window)
        wrap = true; # Prevent text from wrapping
        linebreak = true; # Wrap by word, not character
        textwidth = 0; # Maximum width of text that is being inserted.  A longer line will be
        wrapmargin = 0;

        # Tab options
        tabstop = 2; # Number of spaces a <Tab> in the text stands for (local to buffer)
        shiftwidth = 2; # Number of spaces used for each step of (auto)indent (local to buffer)
        expandtab = true; # Expand <Tab> to spaces in Insert mode (local to buffer)
        autoindent = true; # Do clever autoindenting
        #   broken after white space to get this width.

        # Folding
        foldlevel = 300; # Folds with a level higher than this number will be closed
      };
      #enable = true;
      #defaultEditor = true;
      colorschemes.catppuccin.enable = true;
      viAlias = true;
      vimAlias = true;
      luaLoader.enable = true;

      # Custom groups
      autoGroups = {
        NeotreeOnOpen = {
          clear = true;
        };
        NeotreeOnNewTab = {
          clear = true;
        };
      };

      # Everything that is automatically done when Neovim starts
      # autoCmd = [
      #   {
      #     event = [ "VimEnter" ];
      #     pattern = "*";
      #     group = "NeotreeOnOpen";
      #  callback = {
      #  __raw = ''
      #        function(_)
      #            text_win_id = vim.api.nvim_get_current_win()
      #            vim.cmd("Neotree")
      #            vim.api.nvim_set_current_win(text_win_id)
      #        end
      #      '';
      #    };
      #  }
      #{
      #        event = [ "TabNew" ];
      #        pattern = "*";
      #        group = "NeotreeOnNewTab";
      #        callback = {
      #      __raw = ''
      #        function(_)
      #            text_win_id = vim.api.nvim_get_current_win()
      #            vim.cmd("Neotree")
      #            vim.api.nvim_set_current_win(text_win_id)
      #        end
      #      '';
      #    };
      #  }
      # ];
      #----------Plugins---------------
      plugins.neorg = {
        enable = true;
        settings.load = {
          "core.concealer" = {
            config = {
              icon_preset = "varied";
            };
          };
          "core.defaults" = {
            __empty = null;
          };
          "core.dirman" = {
            config = {
              workspaces = {
                home = "~/Documents/notes";
              };
            };
          };
        };
      };

      plugins.treesitter = {
        enable = true;
        folding.enable = true;
        highlight.enable = true;
        indent.enable = true;
        languageRegister = {
          #markdown = "Avante";
        };
      };

      plugins.conform-nvim = {
        enable = true;
        settings = {
          format_on_save = {
            lsp_fallback = true;
            async = false;
            timeout_ms = 500;
          };
          notify_on_error = true;

          formatters_by_ft = {
            sh = [
              "shellcheck"
              "shfmt"
            ];
            python = [
              "isort"
              "black"
            ];
            #docker = [ "hadolint" ];
            # css = [ "prettier" ];
            # html = [ "prettier" ];
            # json = [ "prettier" ];
            lua = [ "stylua" ];
            # markdown = [ "prettier" ];
            #nix = ["alejandra"];
            #ruby = ["rubyfmt"];
            terraform = [ "tofu_fmt" ];
            tf = [ "tofu_fmt" ];
            #yaml = ["yamlfmt"]; # NOTE: Does not accept empty lines after keys
            # yaml = [ "prettier" ];
          };
        };
      };

      plugins.lsp = {
        enable = true;
        inlayHints = true;
        keymaps = {
          diagnostic = {
            "<leader>E" = "open_float";
            "[" = "goto_prev";
            "]" = "goto_next";
            "<leader>do" = "setloclist";
          };
          lspBuf = {
            "K" = "hover";
            "gD" = "declaration";
            "gd" = "definition";
            "gr" = "references";
            "gI" = "implementation";
            "gy" = "type_definition";
            "<leader>ca" = "code_action";
            "<leader>cr" = "rename";
            "<leader>wl" = "list_workspace_folders";
            "<leader>wr" = "remove_workspace_folder";
            "<leader>wa" = "add_workspace_folder";
          };
        };
        preConfig = ''
          vim.diagnostic.config({
            virtual_text = false,
            severity_sort = true,
            float = {
              border = 'rounded',
              source = 'always',
            },
          })

          vim.lsp.handlers['textDocument/hover'] = vim.lsp.with(
            vim.lsp.handlers.hover,
            {border = 'rounded'}
          )

          vim.lsp.handlers['textDocument/signatureHelp'] = vim.lsp.with(
            vim.lsp.handlers.signature_help,
            {border = 'rounded'}
          )
        '';
        postConfig = ''
          local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
          for type, icon in pairs(signs) do
            local hl = "DiagnosticSign" .. type
            vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
          end
        '';
        servers = {
          pylsp = {
            # NOTE: Trouebleshooting this!
            enable = false;
            settings.plugins = {
              black.enabled = true;
              isort.enabled = true;
              jedi.enabled = true;
              pycodestyle.enabled = true;
              pydocstyle.enabled = true;
              mccabe.enabled = true;
              rope.enabled = true;
              yapf.enabled = true;
            };
          };
          rust_analyzer = {
            enable = true; # Rust
            installCargo = true;
            installRustc = true;
          };
          lua_ls.enable = true; # Lua
          cssls.enable = true; # CSS
          html.enable = true; # HTML
          pyright.enable = true; # Python
          marksman.enable = true; # Markdown
          nil_ls.enable = true; # Nix
          #dockerls.enable = true; # Docker
          #docker_compose_language_service.enable = true; # Docker compose
          bashls.enable = true; # Bash
          yamlls.enable = true; # YAML
          terraformls.enable = true; # Terraform
          #ansiblels.enable = true; #Ansible
          nginx_language_server.enable = true; # Nginx
          #ltex = {
          #  #LaTeX
          #  # English and grammar
          #  enable = true;
          #  autostart = true;
          #  filetypes = [
          #    "norg"
          #    "text"
          #    "txt"
          #    "latex"
          #    "tex"
          #    "html"
          #    "xhtml"
          #  ];
          #  settings = {
          #    additionalRules = {
          #      languageModel = "~/nixos/ngrams/en";
          #    };
          #  };
          #};
        };
      };

      plugins.actions-preview = {
        enable = true;
        #autoLoad = true;
        settings = {
          highlight_command = [
            "require('actions-preview.highlight').delta 'delta --side-by-side'"
            "require('actions-preview.highlight').diff_so_fancy()"
            "require('actions-preview.highlight').diff_highlight()"
          ];
          telescope = {
            layout_config = {
              height = 0.9;
              preview_cutoff = 20;
              preview_height = ''
                function(_, _, max_lines)
                  return max_lines - 15
                end
              '';
              prompt_position = "top";
              width = 0.8;
            };
            layout_strategy = "vertical";
            sorting_strategy = "ascending";
          };
        };
      };

      plugins.telescope = {
        enable = true;
      };

      plugins.mini = {
        enable = true;
      };

      plugins.web-devicons = {
        enable = true;
      };

      plugins.cmp = {
        enable = true;
        settings = {
          autoEnableSources = true;
          performance = {
            debounce = 150;
          };
          sources = [
            { name = "path"; }
            {
              name = "nvim_lsp";
              keywordLength = 1;
            }
            {
              name = "buffer";
              keywordLength = 3;
            }
          ];

          snippet.expand = "function(args) require('luasnip').lsp_expand(args.body) end";
          formatting = {
            fields = [
              "menu"
              "abbr"
              "kind"
            ];
            format = lib.mkForce ''
              function(entry, item)
                local menu_icon = {
                  nvim_lsp = '[LSP]',
                  luasnip = '[SNIP]',
                  buffer = '[BUF]',
                  path = '[PATH]',
                }

                item.menu = menu_icon[entry.source.name]
                return item
              end
            '';
          };

          mapping = lib.mkForce {
            "<Up>" = "cmp.mapping.select_prev_item({behavior = cmp.SelectBehavior.Select})";
            "<Down>" = "cmp.mapping.select_next_item({behavior = cmp.SelectBehavior.Select})";

            "<C-p>" = "cmp.mapping.select_prev_item({behavior = cmp.SelectBehavior.Select})";
            "<C-n>" = "cmp.mapping.select_next_item({behavior = cmp.SelectBehavior.Select})";

            "<C-u>" = "cmp.mapping.scroll_docs(-4)";
            "<C-d>" = "cmp.mapping.scroll_docs(4)";

            "<C-e>" = "cmp.mapping.abort()";
            "<C-y>" = "cmp.mapping.confirm({select = true})";
            "<CR>" = "cmp.mapping.confirm({select = false})";

            "<C-f>" = ''
              cmp.mapping(
                function(fallback)
                  if luasnip.jumpable(1) then
                    luasnip.jump(1)
                  else
                    fallback()
                  end
                end,
                { "i", "s" }
              )
            '';

            "<C-b>" = ''
              cmp.mapping(
                function(fallback)
                  if luasnip.jumpable(-1) then
                    luasnip.jump(-1)
                  else
                    fallback()
                  end
                end,
                { "i", "s" }
              )
            '';

            "<Tab>" = ''
              cmp.mapping(
                function(fallback)
                  local col = vim.fn.col('.') - 1

                  if cmp.visible() then
                    cmp.select_next_item(select_opts)
                  elseif col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') then
                    fallback()
                  else
                    cmp.complete()
                  end
                end,
                { "i", "s" }
              )
            '';

            "<S-Tab>" = ''
              cmp.mapping(
                function(fallback)
                  if cmp.visible() then
                    cmp.select_prev_item(select_opts)
                  else
                    fallback()
                  end
                end,
                { "i", "s" }
              )
            '';
          };
          window = {
            completion = {
              border = "rounded";
              winhighlight = "Normal:Normal,FloatBorder:Normal,CursorLine:Visual,Search:None";
              zindex = 1001;
              scrolloff = 0;
              colOffset = 0;
              sidePadding = 1;
              scrollbar = true;
            };
            documentation = {
              border = "rounded";
              winhighlight = "Normal:Normal,FloatBorder:Normal,CursorLine:Visual,Search:None";
              zindex = 1001;
              maxHeight = 20;
            };
          };
        };
      };

      plugins.cmp-nvim-lsp.enable = true;
      plugins.cmp-buffer.enable = true;
      plugins.cmp-path.enable = true;
      plugins.cmp-treesitter.enable = true;
      plugins.trouble = {
        enable = true;
        settings = { };
      };
      plugins.none-ls = {
        enable = true;
        sources.formatting = {
          black.enable = true;
          alejandra.enable = true;
          hclfmt.enable = true;
          opentofu_fmt.enable = true;
          # prettier.enable = true;
          sqlformat.enable = true;
          stylua.enable = true;
          yamlfmt.enable = true;
        };
        sources.diagnostics = {
          trivy.enable = true;
          yamllint.enable = true;
        };
      };

      plugins.lint = {
        enable = true;
        lintersByFt = {
          text = [ "vale" ];
          json = [ "jsonlint" ];
          # markdown = [ "prettier" ];
          #ruby = ["rubyfmt"];
          #dockerfile = [ "hadolint" ];
          terraform = [ "tofu_fmt" ];
          tf = [ "tofu_fmt" ];
          bash = [ "shellcheck" ];
          yaml = [ "yamlfmt" ];
          #nix = ["alejandra"];
          go = [ "golangci-lint" ];
          haskell = [ "hlint" ];
          lua = [ "selene" ];
        };
        linters = {
          #hadolint = {
          #  cmd = "${pkgs.hadolint}/bin/hadolint";
          #};
          #alejandra = {
          #  cmd = "${pkgs.alejandra}/bin/alejandra";
          #};
        };
      };

      # AI IDE
      #plugins.aider = {
      #  enable = true;
      #}
      # plugins.avante.enable = true;
      # plugins.avante.settings = {
      #   diff = {
      #     autojump = true;
      #     debug = false;
      #     list_opener = "copen";
      #   };
      #   highlights = {
      #     diff = {
      #       current = "DiffText";
      #       incoming = "DiffAdd";
      #     };
      #   };
      #   hints = {
      #     enabled = true;
      #   };
      #   mappings = {
      #     diff = {
      #       both = "cb";
      #       next = "]x";
      #       none = "c0";
      #       ours = "co";
      #       prev = "[x";
      #       theirs = "ct";
      #     };
      #   };
      #   provider = "ollama";
      #   auto_suggestions_provider = "ollama";
      #   providers = {
      #     ollama = {
      #       endpoint = "http://127.0.0.1:11434";
      #       model = "qwen2.5-coder:1.5b";
      #       # Nixvim's raw type allows lua where another type would be required
      #       # parse_curl_args.__raw = "function(opts, code_opts)
      #       #   local headers = {
      #       #     [\"Content-Type\"] = \"application/json\",
      #       #     [\"Authorization\"] = \"authorization_token\",
      #       #   }

      #       #   return {
      #       #     url = opts.endpoint,
      #       #     timeout = base.timeout,
      #       #     insecure = true,
      #       #     headers = headers,
      #       #     body = vim.tbl_deep_extend(\"force\", {
      #       #       model = opts.model,
      #       #       temperature = 0,
      #       #       topK = -1,
      #       #       topP = -1,
      #       #       maxTokensToSample = 4000,
      #       #       stream = true,
      #       #       messages = M.parse_messages(code_opts),
      #       #     }, {})
      #       #   }
      #       #   end";
      #       # parse_response.__raw = "parse_response,";
      #     };
      #   };
      #   windows = {
      #     sidebar_header = {
      #       align = "center";
      #       rounded = true;
      #     };
      #     width = 30;
      #     wrap = true;
      #   };
      # };

      plugins.render-markdown = {
        enable = true;
        settings = {
          enabled = true;
          file_types = [
            "markdown"
            "Avante"
          ];
          code = {
            above = " ";
            below = " ";
            border = "thick";
            language_pad = 2;
            left_pad = 2;
            position = "right";
            right_pad = 2;
            sign = false;
            width = "block";
          };
        };
      };
      plugins.snacks = {
        enable = true;
        settings = {
          bigfile.enable = true;
          input.enable = true;
          notifier.enable = true;
          quickfile.enable = true;
          statuscolumn.enable = true;
          words.enable = true;
          scroll.enable = true;
          scope.enable = true;
        };
      };
      plugins.nui.enable = true;
      plugins.neotest.enable = true;
      plugins.neotest.adapters.plenary.enable = true;
      plugins.img-clip.enable = true;
      #plugins.fzf-lua.enable = true;
      plugins.yazi = {
        enable = true;
        settings = {
          enable_mouse_support = true;
        };
      };
      plugins.neo-tree = {
        enable = true;
        autoLoad = true;
        settings = {
          close_if_last_window = true;
          filesystem = {
            follow_current_file = {
              enabled = true;
              leave_dirs_open = true;
            };
            neo-tree-netrw-hijack = "disabled";
          };
          hide_dotfiles = false;
        };
      };
      plugins.dap-ui = {
        # Debugger UI
        enable = false;
        autoLoad = true;
      };
      plugins.dap-view = {
        # Another Debugger UI
        enable = true;
        autoLoad = true;
        settings = {
          winbar = {
            controls = {
              enabled = true;
            };
          };
          windows = {
            terminal = {
              position = "right";
            };
          };
        };
      };
      plugins.dap-lldb = {
        enable = true;
      };
      plugins.dap = {
        enable = true;
        adapters = {
          executables = {
            gdb = {
              command = "${pkgs.gdb}/bin/gdb";
              args = [
                "--interpreter=dap"
                "--eval-command"
                "set print pretty on"
              ];
            };
            rust-gdb = {
              command = "${pkgs.rustc}/bin/rust-gdb";
              args = [
                "--interpreter=dap"
                "--eval-command"
                "set print pretty on"
              ];
            };
          };
        };
        configurations = rec {
          c = [
            {
              type = "gdb";
              request = "launch";
              name = "Launch";
              program.__raw = ''
                function()
                  return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                end
              '';
              cwd = "\${workspaceFolder}";
              stopOnEntry = false;
            }
            {
              type = "gdb";
              request = "attach";
              name = "Attach to process";
              pid.__raw = "require('dap.utils').pick_process";
              cwd = "\${workspaceFolder}";
            }
            #{
            #  name = "Attach to gdbserver :4711";
            #  type = "gdb";
            #  request = "attach";
            #  target = "localhost:4711";
            #  program.__raw = ''
            #    function()
            #      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
            #    end
            #  '';
            #  cwd = "\${workspaceFolder}";
            #}
          ];
          cpp = c;
          rust = [
            {
              type = "rust-gdb";
              request = "launch";
              name = "Launch";
              program.__raw = ''
                function()
                  return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
                end
              '';
              cwd = "\${workspaceFolder}";
              stopOnEntry = false;
            }
            {
              type = "rust-gdb";
              request = "attach";
              name = "Attach to process";
              pid.__raw = "require('dap.utils').pick_process";
              cwd = "\${workspaceFolder}";
            }
            #{
            #  name = "Attach to gdbserver :4711";
            #  type = "rustgdb";
            #  request = "attach";
            #  target = "localhost:4711";
            #  program.__raw = ''
            #    function()
            #      return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
            #    end
            #  '';
            #  cwd = "\${workspaceFolder}";
            #}
          ];
        };
      };
      #----------End-Plugins----------------
      extraPlugins = [
      ];
      dependencies = {
        #tree-sitter.enable = true;
        #nodejs.enable = true;
      };
    };
  };
}
