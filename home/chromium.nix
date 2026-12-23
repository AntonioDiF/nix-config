{ pkgs, ... }: {
  programs.chromium = {
    enable = true;

    # Chromium 157 no longer loads Manifest V2 extensions, so the Firefox
    # uBlock Origin has no working Chromium equivalent; uBlock Origin Lite is
    # its MV3 successor.
    extensions = [
      { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # uBlock Origin Lite
      { id = "eningockdidmgiojffjmkdblpjocbhgh"; } # Header Editor Lite (same project as the Firefox addon)
      { id = "mmceomefpggocbbokghdkndlkcnbpbaj"; } # Skip Redirect - Direct Link & URL Unwrapper (unofficial; the Firefox Skip Redirect has no Chrome port)
    ];

    dictionaries = [ pkgs.hunspellDictsChromium.en_US ];
  };
}
