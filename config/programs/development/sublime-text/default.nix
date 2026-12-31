{ pkgs, config, ... }:
let
  cargoFlags = [
    "-p"
    "gml-parser"
    "--bin"
    "format"
  ];
  gml-format = pkgs.rustPlatform.buildRustPackage rec {
    pname = "gml-format";
    version = "447dabaa17365304946243fee32c4c8db78e0a32";

    src = pkgs.fetchFromGitHub {
      owner = "Rayzeq";
      repo = "tryfol";
      rev = version;
      hash = "sha256-edo/ziIu2z9BjfV+YxWhy/YQfAndeon5uu2tLD0KWCU=";
    };

    cargoHash = "sha256-4wroCl82KeO9tVKO+9/o1EGXX2p8feI4JrWFdsBaWIg=";

    cargoBuildFlags = cargoFlags;
    cargoTestFlags = cargoFlags;
  };
in
{
  sublime-text = {
    enable = true;

    settings = {
      theme = "Adaptive.sublime-theme";
      color_scheme = "Monokai.sublime-color-scheme";
      file_icon_theme = [ "FileIcons (color).sublime-file-icons" ];
      show_encoding = true;
      show_line_endings = true;
      copy_with_empty_selection = false;
      ignored_packages = [ "Vintage" ];
      relative_line_numbers = true;
      index_files = true;
    };
    font = builtins.head config.fonts.monospace;
    keymap = [
      {
        keys = [ "ctrl+alt+up" ];
        command = "select_lines";
        args.forward = false;
      }
      {
        keys = [ "ctrl+alt+down" ];
        command = "select_lines";
        args.forward = true;
      }
      {
        keys = [ "ctrl+keypad_divide" ];
        command = "toggle_comment";
        args.block = false;
      }
      {
        keys = [ "ctrl+shift+keypad_divide" ];
        command = "toggle_comment";
        args.block = true;
      }
      {
        keys = [ "ctrl+5" ];
        command = "bh_key";
        args.plugin.command = "bh_modules.foldbracket";
      }
      # Select text between brackets
      {
        no_outside_adj = null;
        keys = [ "ctrl+shift+5" ];
        command = "bh_key";
        args = {
          lines = true;
          plugin.command = "bh_modules.bracketselect";
        };
      }
      {
        keys = [ "ctrl+alt+5" ];
        command = "swap_brackets";
      }
      {
        keys = [ "ctrl+=" ];
        command = "reset_font_size";
      }
      {
        keys = [ "f2" ];
        command = "lsp_symbol_rename";
        context = [{
          key = "lsp.session_with_capability";
          operand = "renameProvider";
        }];
      }
      {
        keys = [ "ctrl+alt+left" ];
        command = "prev_view";
      }
      {
        keys = [ "ctrl+alt+right" ];
        command = "next_view";
      }
      {
        keys = [ "ctrl+shift+k" ];
        command = "open_terminal";
      }
      {
        keys = [
          "ctrl+alt+shift+left"
        ];
        command = "move_tab";
        args = {
          position = "-1";
        };
      }
      {
        keys = [
          "ctrl+alt+shift+right"
        ];
        command = "move_tab";
        args = {
          position = "+1";
        };
      }
    ];
    plugins = {
      ANSIescape = { };
      AutoFoldCode = { };
      BracketHighlighter = { };
      Direnv = { };
      LSP.settings = {
        inhibit_word_completions = true;
        lsp_format_on_save = true;
        lsp_code_actions_on_save = {
          "source.fixAll" = true;
          "source.addMissingImports" = true;
          "source.organizeImports" = true;
        };
        show_inlay_hints = true;
        semantic_highlighting = true;
      };
      LanguageServers = {
        managed = false;
        settings = {
          qmlls = {
            enabled = true;
            command = [ "${pkgs.kdePackages.qtdeclarative}/bin/qmlls" ];
            selector = "source.qml";
          };
          postgres-ls = {
            enabled = true;
            command = [ "${pkgs.postgres-language-server}/bin/postgres-language-server" "lsp-proxy" ];
            selector = "source.sql.psql";
          };
        };
      };
      LSP-bash = { };
      LSP-clangd.settings = {
        binary = "custom";
        initializationOptions.custom_command = [ "${pkgs.clang-tools}/bin/clangd" ];
      };
      LSP-css.settings = {
        # Formatting is provided by LSP-biome
        disabled_capabilities = {
          documentFormattingProvider = true;
          documentRangeFormattingProvider = true;
        };
      };
      LSP-html.settings = {
        settings.html.format = {
          indentHandlebars = true;
          templating = true;

          wrapAttributes = "preserve";
        };
      };
      LSP-json.settings.settings.json.keepLines.enable = true;
      LSP-marksman.settings.command = [ "${pkgs.marksman}/bin/marksman" ];
      LSP-rust-analyzer.settings = {
        server_path = "${pkgs.rustup}/bin/rust-analyzer";
        initialization_options = {
          assist.emitMustUse = true;
          check.command = "clippy";
          check.extraArgs = [
            "--"
            "-W"
            "clippy::pedantic"
            "-W"
            "clippy::cargo"
            "-W"
            "clippy::nursery"
            #"-W" "missing_docs"
            #"-W" "clippy::missing_docs_in_private_items"
            #"-W" "clippy::std_instead_of_core"
            #"-W" "clippy::std_instead_of_alloc"
            "-W"
            "clippy::alloc_instead_of_core"
            "-W"
            "missing_debug_implementations"
            "-W"
            "clippy::todo"
            "-W"
            "clippy::clone_on_ref_ptr"
            "-W"
            "clippy::unwrap_used"
            "-W"
            "clippy::allow_attributes_without_reason"

            "-A"
            "clippy::missing_errors_doc"
            # Annoying clippy :)
            #"-W" "clippy::all"
            #"-W" "clippy::restriction"
            #"-A" "clippy::implicit_return"
            #"-A" "clippy::question_mark_used"
            #"-A" "clippy::exhaustive_structs"
            #"-A" "clippy::missing_inline_in_public_items"
          ];
        };
      };
      LSP-typescript.settings = {
        # Formatting is provided by LSP-biome
        disabled_capabilities = {
          documentFormattingProvider = true;
          documentRangeFormattingProvider = true;
        };
        settings.typescript = {
          inlayHints = {
            includeInlayFunctionParameterTypeHints = true;
            includeInlayFunctionLikeReturnTypeHints = true;
            includeInlayParameterNameHints = "literals";
            includeInlayVariableTypeHints = true;
          };
        };
      };
      LSP-biome = { };
      LSP-lemminix = { };
      Fmt.settings = {
        rules = [
          {
            selector = "source.gml";
            cmd = [ "${gml-format}/bin/format" ];
            format_on_save = true;
            merge_type = "diff";
          }
        ];
      };
      # for continuing block comments
      DoxyDoxygen = { };
      Debugger = { };
      Nix = { };
      SublimeRandomCrap.repository = "https://github.com/facelessuser/SublimeRandomCrap";
      Terminus = { };
      Sass = { };
      "Icons - FileIcons" = { };
      MoveTab = { };
      QML = { };
      HTML = {
        managed = false;
        settings.extensions = [ "hbs" ];
      };
      JavaScript = {
        managed = false;
        overrides."Fold.tmPreferences" = ./JS_Fold.tmPreferences;
      };
      Rust = {
        managed = false;
        overrides."Fold.tmPreferences" = ./Rust_Fold.tmPreferences;
      };
      TypeScript = {
        managed = false;
        settings.lsp_code_actions_on_save = {
          "source.organizeImports" = false;
          "source.organizeImports.biome" = true;
        };
      };
    };
  };
}
