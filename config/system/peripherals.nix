{ systemConfig, ... }: {
  system = {
    hardware.logitech.wireless.enable = true;
    services.ratbagd.enable = true;

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };

    boot.extraModulePackages = with systemConfig.boot.kernelPackages; [ ddcci-driver ];
    boot.kernelModules = [ "ddcci-backlight" ];
    systemd.services.ddcci-attach = {
      description = "Attach ddcci to AMDGPU I2C buses";
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-modules-load.service" ];
      startLimitIntervalSec = 0;
      serviceConfig.Type = "oneshot";
      script = ''
        sleep 2 # give the monitor time to answer DDC/CI

        for adapter in /sys/bus/i2c/devices/i2c-*; do
          [[ $(< "$adapter/name") == "AMDGPU DM "@(i2c|aux)" hw bus "* ]] || continue
          bus=''${adapter##*-}

          # remove a stale or failed device so it gets probed again
          if [[ -e /sys/bus/i2c/devices/$bus-0037 ]]; then
            echo 0x37 > "$adapter/delete_device"
          fi
          echo ddcci 0x37 > "$adapter/new_device"
        done
      '';
    };
    services.udev.extraRules = ''
      ACTION=="change", SUBSYSTEM=="drm", ENV{HOTPLUG}=="1", RUN+="${systemConfig.systemd.package}/bin/systemctl --no-block restart ddcci-attach.service"
    '';
  };
}
