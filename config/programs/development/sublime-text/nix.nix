{ pkgs, nib, ... }: {
  sublime-text = {
    snippets.nix-shell = {
      content = ''
        { pkgs ? import <nixpkgs> {} }:
        pkgs.mkShell {
          packages = with pkgs; [
            $1
          ];
          shellHook = '''
            $2
          ''';
        }
      '';
      tabTrigger = "shell";
      scope = "source.nix";
    };
    plugins.LanguageServers.settings.nib = {
      enabled = true;
      command = [ "${nib.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/nib" "lsp" ];
      selector = "source.nix";
    };
  };
  hm.xdg.configFile."nib/nib.toml".source = (pkgs.formats.toml { }).generate "nib-config" {
    lint = {
      ignore = [ "shadowed-binding" ];
    };
    eval = {
      import-from-derivation = true;
    };
    format = {
      command = [ "${pkgs.nixpkgs-fmt}/bin/nixpkgs-fmt" ];
    };
  };
}
