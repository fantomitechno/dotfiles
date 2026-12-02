{
  pkgs,
  pkg-unstable,
  ...
}:

{
  environment.systemPackages = [
    pkgs.fluffychat
    pkg-unstable.vesktop
    pkgs.signal-desktop
  ];
}
