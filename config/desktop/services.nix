{
  system.services = {
    upower.enable = true;
    power-profiles-daemon.enable = true;
  };
  hm.services = {
    playerctld.enable = true;
    poweralertd.enable = true;
  };
  wayland-pipewire-idle-inhibit.enable = true;
}
