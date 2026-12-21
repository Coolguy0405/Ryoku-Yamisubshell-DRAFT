# Yami

## What it does

Yami (闇, darkness) is Trendorin's pixel-art Wayland shell, drawn in whole pixels: dark graphite, one accent colour, crisp pixel fonts. This port brings its bar to Ryoku: pixel separators, workspaces, the active window, tray, network, keyboard layout, CPU and memory gauges, battery, power profile, volume, brightness and a pixel clock. Its launcher, dock, clipboard, power menu, notification card and OSD are parts you can pick on their own. The bar keeps Yami's graphite palette; its panels follow the palette you picked, and compositor, audio, network and battery work goes through Ryoku's services (`Wm`, `shell.services`, `shell.barkit`), never a compositor API.

## How you use it

Apply the **Yami** subshell in Ryoku Settings › Desktop › Subshells, or wear just its bar from Appearance › Bar and mix its parts from the store shelves. Its two settings — show the active window, show the clock — live on Desktop › Subshell settings and apply live.

## Why install it

It is the whole-pixel Yami look on Ryoku's engine: no second shell process, no duplicated services, and every part works with Ryoku's own launcher, dock and widgets.

## Layout and limits

`qml/components/bar/yami/` is the bar; `qml/components/<kind>/yami-*/` are the parts; `qml/Scene.qml` is the full bundle's (empty) extras entry; fonts and licences sit in `data/fonts/`. Not ported yet: Yami's desktop widgets, lock screen and its Rust-only modules. Compositor keys stay Ryoku's (`data/KEYBINDINGS.md`).

## Credits

Upstream [yami](https://github.com/Trendorin/yami) by Trendorin, MIT — this is a port, kept in step with upstream commit `d220812b` (see `PROVENANCE.txt`). Ryoku port by Coolguy0405.
