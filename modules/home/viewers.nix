# Viewers for files opened from other apps (xdg-open, the portal, Telegram,
# Firefox downloads, udiskie): zathura for documents, imv for images, mpv for
# video and audio. Without these defaults, PDFs and videos opened nowhere and
# images opened in a terminal (kitty's `kitty +open` claims image/*).
#
# Themed like the rest of the desktop: neutral greys, the accent only for
# search matches and links, the neutral selection grey.
{ lib, theme, ... }:
let
  inherit (theme) colors mix;
  selection = mix colors.background colors.foreground theme.tint.selection;

  defaultsFor = app: types: lib.genAttrs types (_: app);

  documents = [
    "application/pdf"
    "application/epub+zip"
    "image/vnd.djvu"
    "application/postscript"
  ];

  images = [
    "image/png"
    "image/jpeg"
    "image/gif"
    "image/webp"
    "image/bmp"
    "image/tiff"
    "image/avif"
    "image/heif"
    "image/svg+xml"
  ];

  media = [
    "video/mp4"
    "video/x-matroska"
    "video/webm"
    "video/quicktime"
    "video/x-msvideo"
    "video/mpeg"
    "video/ogg"
    "audio/mpeg"
    "audio/flac"
    "audio/ogg"
    "audio/wav"
    "audio/x-wav"
    "audio/mp4"
    "audio/opus"
  ];
in
{
  programs = {
    zathura = {
      enable = true;
      options = {
        # Copy selections to the clipboard, not just the primary selection.
        selection-clipboard = "clipboard";

        default-bg = colors.background;
        default-fg = colors.foreground;
        statusbar-bg = colors.surface;
        statusbar-fg = colors.muted;
        inputbar-bg = colors.surface;
        inputbar-fg = colors.foreground;
        notification-bg = colors.surface;
        notification-fg = colors.foreground;
        notification-error-bg = colors.surface;
        notification-error-fg = colors.red;
        notification-warning-bg = colors.surface;
        notification-warning-fg = colors.yellow;
        completion-bg = colors.surface;
        completion-fg = colors.foreground;
        completion-group-bg = colors.surface;
        completion-group-fg = colors.muted;
        completion-highlight-bg = selection;
        completion-highlight-fg = colors.foreground;
        index-bg = colors.background;
        index-fg = colors.foreground;
        index-active-bg = selection;
        index-active-fg = colors.foreground;

        # Search matches in the accent, drawn see-through over the page
        # (zathura's highlight-transparency).
        highlight-color = colors.accent;
        highlight-active-color = colors.accent;
        highlight-fg = colors.background;

        # Ctrl+R recolours the page into the palette for night reading.
        recolor-darkcolor = colors.foreground;
        recolor-lightcolor = colors.background;
        recolor-keephue = true;
      };
    };

    imv = {
      enable = true;
      settings.options.background = theme.hex colors.background;
    };

    mpv = {
      enable = true;
      # Decode on the iGPU through VA-API (intel-media-driver, see
      # hosts/zenbook), falling back to software for codecs it can't do.
      config.hwdec = "auto-safe";
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      defaultsFor "org.pwmt.zathura.desktop" documents
      // defaultsFor "imv.desktop" images
      // defaultsFor "mpv.desktop" media
      // {
        # Link handlers the apps registered themselves before this file was
        # managed; Home Manager now owns mimeapps.list, so they live here.
        "x-scheme-handler/discord" = "vesktop.desktop";
        "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
        "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
      };
  };
}
