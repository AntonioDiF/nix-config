{ ... }: {
  # Chromium on Linux only reads policies from /etc/chromium/policies/managed.
  # Home Manager's programs.chromium cannot write there, so the policies live
  # in the NixOS module while the package/extensions live in home/chromium.nix.
  programs.chromium = {
    enable = true;

    extraOpts = {
      # Every window is incognito; normal windows cannot be opened.
      IncognitoModeAvailability = 2;

      # Belt-and-suspenders "save nothing". Forced incognito already keeps
      # data in memory only, but this also covers unclean exits.
      SavingBrowserHistoryDisabled = true;
      ClearBrowsingDataOnExitList = [
        "browsing_history"
        "download_history"
        "cookies_and_other_site_data"
        "cached_images_and_files"
        "autofill"
        "password_signin"
        "site_settings"
      ];

      # Cookies only for the lifetime of the session. Background mode would
      # keep that session alive after the last window closes, so turn it off.
      DefaultCookiesSetting = 4;
      BackgroundModeEnabled = false;
      BlockThirdPartyCookies = true;

      # No account, sync, or telemetry (closest to arkenfox defaults).
      BrowserSignin = 0;
      SyncDisabled = true;
      MetricsReportingEnabled = false;
      UrlKeyedAnonymizedDataCollectionEnabled = false;
      NetworkPredictionOptions = 2;
      SearchSuggestEnabled = false;

      # Never store credentials or autofill data.
      PasswordManagerEnabled = false;
      AutofillSettings = [
        {
          url_pattern = "*";
          blocked_types = ["all"];
        }
      ];

      DefaultBrowserSettingEnabled = false;
    };
  };
}
