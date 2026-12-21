# Yami

Yami (闇, darkness) is Trendorin's pixel-art Wayland shell, drawn in whole pixels: dark graphite, one accent colour, crisp pixel fonts. This port brings Yami's bar to Ryoku as a bar subshell: pixel separators, workspaces, the active window, tray, network, keyboard layout, CPU and memory gauges, battery, power profile, volume, brightness and a pixel clock.

Alongside the bar it installs Yami-styled surfaces you can use on their own: launcher, dock, clipboard, power menu, notification card and OSD. The bar keeps Yami's graphite palette; compositor, audio, network and battery work goes through Ryoku's services (`Wm`, `shell.services`, `shell.barkit`), never a compositor API.

## How you use it

Apply the **Yami** subshell in Ryoku Settings › Desktop › Subshells. Its bar is its entry and runs on each screen. Two settings — show the active window, show the clock — live on Desktop › Subshell settings and apply live.

## Layout and limits

`qml/components/bar/yami/Main.qml` is the bar and the subshell's entry. `qml/components/<kind>/yami-*/` are the optional surfaces; `data/KEYBINDINGS.md` is an audit showing every global shortcut stays with Ryoku. Not ported yet: upstream's desktop widgets, lock screen and Rust-only modules.

## Credits

Upstream [yami](https://github.com/Trendorin/yami) by Trendorin, MIT — this is a port, kept in step with upstream commit `d220812b` (see `PROVENANCE.txt`). Ryoku port by Coolguy0405.
