# Developing the plugin

`Panel.qml` defines the bar icon, reads settings and opens the QML panel.
`ui/PanelContent.qml` handles panel input. `ui/HueBridge.qml` runs huego
commands and listens to `huego events` for changes. On multi-monitor setups,
one instance reads the bridge and shares its state with the other panels.

Edit the command, keymap and parsing logic in `src/`. Build and test with Node 24.

```sh
npm ci
npm run build
npm run check
```

The build produces `lib/hue.js`. Commit it with changes to `src/` so Omarchy
can load the plugin directly from Git. The checks cover types, lint, tests
and whether the generated library is up to date.

To try a local checkout, pass its path to Omarchy.

```sh
omarchy plugin add ~/code/omarchy-hue
```
