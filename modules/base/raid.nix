{ ... }: {
  # Enable software RAID
  boot.swraid.enable = true;
  boot.swraid.mdadmConf = ''
    MAILADDR=nobody@nowhere
  '';
}
