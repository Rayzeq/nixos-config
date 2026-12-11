{
  system.services.upower.enable = true;
  system.services.power-profiles-daemon.enable = true;
  hm.services = {
    playerctld.enable = true;
    poweralertd.enable = true;
  };
  wayland-pipewire-idle-inhibit.enable = true;
}
