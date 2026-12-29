{ lib, ... }: {
  imports = lib.import { exclude = [ ../../config/shell/nh.nix ]; } [
    ../../config/shell
    ../../config/desktop/fonts.nix
    # needed to provide shell definitions for xterm-kitty
    ../../config/desktop/kitty.nix
  ];
}
