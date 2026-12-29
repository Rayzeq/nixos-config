{ config, ... }: {
  sunsetr = {
    enable = true;

    night.gamma = 80;
    inherit (config.globals) latitude longitude;
  };
}
