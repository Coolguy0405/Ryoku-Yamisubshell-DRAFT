# Yami

Yami (闇, darkness) is Trendorin's pixel-art Wayland shell, drawn in whole pixels: dark graphite, one accent colour, crisp pixel fonts. This port brings Yami to Ryoku as a subshell:

- **Bar** — the subshell's entry, runs on each screen: pixel separators, workspaces, the active window, tray, network, keyboard layout, CPU and RAM gauges, battery, power profile, volume, brightness and a pixel clock. Its toggles live in Desktop › Subshell settings and apply live.
- **Surfaces** — launcher, dock, clipboard, power menu, notification card and OSD, installable from the preset or individually.
- **Lock face** — the 闇 kanji, clock, date and password field, drawn inside Ryoku's lock process.
- **Desktop widgets** — clock, CPU/RAM graph and weather on Ryoku's desktop.

Compositor, audio, network and battery work goes through Ryoku's services (`Wm`, `shell.services`, `shell.barkit`), never a compositor API. Not ported from upstream: widgets' wallpaper backgrounds, lock screen sounds, the settings app's theme tabs, and upstream's Rust-only modules.

## How you use it

Apply the **Yami** subshell in Ryoku Settings › Desktop › Subshells, or pick its bar from Appearance › Bar and its surfaces from the store shelves.

## Credits

Upstream [yami](https://github.com/Trendorin/yami) by Trendorin, MIT — this is a port, kept in step with upstream commit `d220812b` (see `PROVENANCE.txt`). Ryoku port by Coolguy0405.
