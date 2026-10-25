{ pkgs, username, ... }:
{
  imports = [
    ./hardware.nix
    ../../modules/system
  ];

  networking.hostName = "zenbook";

  # Kept out of hardware.nix, which nixos-generate-config may overwrite.
  hardware.cpu.intel.npu.enable = true;

  # Hibernation resumes from the disk swap partition (zram can't hold an
  # image). It is 8 GiB against 16 GiB of RAM: the compressed image usually
  # fits, but hibernating with memory nearly full can fail.
  boot.resumeDevice = "/dev/disk/by-uuid/2bd39254-b17f-49f4-8841-89b60b0ce51a";

  # VA-API driver for the Arrow Lake iGPU, so browsers and mpv decode video on
  # the GPU instead of the CPU.
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
    ];
  };

  # Keep this at the release first installed; it is not the package version.
  system.stateVersion = "26.05";
}
