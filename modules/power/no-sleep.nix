{ ... }: {
  # Disable all sleep options (sleep, hibernation, suspend, etc.)
  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspend = "no";
    AllowSuspendThenHibernate = "no";
  };
}
