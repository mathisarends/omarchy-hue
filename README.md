# Hue for Omarchy

Philips Hue in the [Omarchy](https://omarchy.org) bar. One bulb icon, one
keyboard-first panel: switch rooms and zones, set brightness, pick scenes and
run your own favorites without touching the mouse.

<details open>
<summary>💡 Hue · Panel preview</summary>

<img src="docs/hue-panel.gif" width="440" alt="The Hue demo panel dims the living room, searches for the Read scene, applies it at 90%, then switches on the bedroom.">

</details>

**Try it yourself.** Open [the standalone demo](docs/hue-demo.html) in your
browser. On GitHub, use **Download raw file** first. Click a room to switch it,
drag across its row to dim it, or press `s` and type a scene name. The demo
uses three simulated rooms and works offline.

The native omarchy-shell plugin (QML) talks to the bridge through
[huego](https://github.com/mathisarends/huego), a small Hue CLI. Changes made
anywhere else, like the Hue app, a switch or a sensor, show up live.

- **Bar icon**: click to open the panel, scroll for brightness, right click to switch on or off, middle click for all off
- **Room dimmers**: click a row to switch the lights or drag horizontally to dim. The last row controls the whole home. Set `target` to `room:Office` to put Office first.
- **Scenes**: click the scene name or right-click a room to open its searchable list. A check mark identifies the active scene. Use Shift + Left/Right for an immediate scene change.
- **Favorites**: your own one-key shortcuts from a plain text file
- **Keyboard**: everything has a key, and every key can be changed
- **Global shortcuts**: control the lights from Hyprland without opening the panel
- Follows your Omarchy theme, works with multiple monitors, English and German

## Install

### One command

```sh
curl -fsSL https://raw.githubusercontent.com/mathisarends/omarchy-hue/main/install.sh | bash
```

This installs **[huego v0.3.0](https://github.com/mathisarends/huego/releases/tag/v0.3.0)**
to `~/.local/bin` (checksum-verified) and adds the widget with
`omarchy plugin add`.

### Step by step

1. Install huego, pinned to [v0.3.0](https://github.com/mathisarends/huego/releases/tag/v0.3.0).
   Use either the release binary:

   ```sh
   curl -fsSL -o /tmp/huego.tar.gz \
     https://github.com/mathisarends/huego/releases/download/v0.3.0/huego_linux_amd64.tar.gz
   tar -xzf /tmp/huego.tar.gz -C /tmp huego
   install -m 0755 /tmp/huego ~/.local/bin/huego
   ```

   (On ARM, use `huego_linux_arm64.tar.gz`.) Or build it with Go:

   ```sh
   go install github.com/mathisarends/huego@v0.3.0
   ```

2. Pair it with your bridge. Press the link button on the bridge, then run:

   ```sh
   huego setup
   ```

3. Add the widget:

   ```sh
   omarchy plugin add https://github.com/mathisarends/omarchy-hue
   ```

If huego is missing or the bridge isn't paired yet, the panel tells you and
offers an **Install huego** or **Pair bridge** button.

### Updating

Run the install command again. It updates huego and the widget together;
`omarchy plugin update` alone leaves huego as it is.

This version needs huego v0.3.0, which replaced `on`, `off`, `brightness`,
`color` and the other control commands with a single `update` command. Favorites
written for v0.2.0 have to be changed once:

| v0.2.0 | v0.3.0 |
| --- | --- |
| `home off -t 10` | `home update --off -t 10` |
| `room on Office -b 80` | `room update Office --on -b 80` |
| `room toggle Office` | `room update Office --toggle` |
| `room brightness Office 40` | `room update Office -b 40` |
| `room brighten Office 20`, `room dim Office 20` | `room update Office --brightness-delta 20`, `… --brightness-delta -20` |
| `room temperature Office 5000` | `room update Office --temperature 5000` |
| `light color Lamp red` | `light update Lamp --color red` |
| `light effect Lamp candle` | `light update Lamp --effect candle` |
| `smart-scene activate X`, `smart-scene deactivate X` | `smart-scene update X --active true`, `… --active false` |
| `automation enable X`, `automation disable X` | `automation update X --enabled true`, `… --enabled false` |
| `sensor enable <device>`, `sensor disable <device>` | `device update <device> --sensors-enabled true`, `… --sensors-enabled false` |

`scene activate` is unchanged.

## Keys

Open the panel by clicking the bulb, or with a global shortcut (see below).

| Key | Action |
| --- | --- |
| `j` `k` / arrows | move up and down |
| `h` `l` / Left Right | dim or brighten the selected room, zone or home |
| `g` `G` / Home End | first / last |
| Enter / Space | switch the selected row on or off |
| `s` or `o` | search scenes for the selected room or zone. Type to filter, use ↑/↓ to choose, Enter to apply or Esc to return |
| Shift + Left / Right | immediately activate the previous / next scene |
| `1` … `9` | toggle the corresponding room |
| `0` | toggle the whole home |
| Alt + `1` … `9` | run the corresponding favorite |
| `a` / `A` | all lights off / on |
| `r` | refresh |
| `e` | edit favorites |
| `?` | show your current shortcuts, rooms and favorites. Esc returns to the selected row |
| `q` / Esc | close |
| Tab | move to the next panel |

### Changing keys

Add a `keys` object to the widget's settings. You only need to list the actions
you want to change; the others keep their default. Each value is a list of
keys separated by spaces.

```jsonc
// ~/.config/omarchy/shell.json, in bar.layout
{
  "id": "mathisarends.hue",
  "keys": {
    "allOff": "x ctrl+a",
    "refresh": "F5",
    "expand": "/ s"
  }
}
```

| Action | Default |
| --- | --- |
| `down` | `j Down` |
| `up` | `k Up` |
| `left` | `h Left` |
| `right` | `l Right` |
| `first` | `g Home` |
| `last` | `G End` |
| `activate` | `Return Enter Space` |
| `expand` | `s o` (open scene search) |
| `previousScene` / `nextScene` | `shift+Left` / `shift+Right` |
| `rooms` | `1 2 3 4 5 6 7 8 9` |
| `toggleHome` | `0` |
| `close` | `q` |
| `allOff` | `a` |
| `allOn` | `A` |
| `refresh` | `r` |
| `editFavorites` | `e` |
| `help` | `?` |
| `favorites` | `alt+1 alt+2 alt+3 alt+4 alt+5 alt+6 alt+7 alt+8 alt+9` |

Key names:
- Any single character.
- `Return`, `Enter`, `Space`, `Backspace`, `Delete`, `Insert`, `Home`, `End`, `PageUp`, `PageDown`, the arrows `Up` `Down` `Left` `Right`, and `F1` to `F12`.
- Modifiers: `ctrl+`, `alt+`, `super+` and `shift+`.

Uppercase letters mean Shift, so `A` is the same as `shift+a`. Set an action to
`""` to turn it off. Escape and Tab always keep their meaning.

Press `?` in the room list to see the keys that actually apply. The footer
shows a short reminder. Hide it with `"showHints": false`.

### Personalize it with your coding agent

You can describe the setup in your own words. For example:

> On this computer I want 1 to switch my office, 2 to switch the living room,
> and / to find a scene. Make the office the first room when I open Hue.
> Keep my existing favorites and other bar settings.

The agent can read room names and IDs with `huego room list --json`, then merge
the requested fields into the existing `mathisarends.hue` entry under
`bar.layout` in `~/.config/omarchy/shell.json`. If the entry is a string,
expand it to an object with the same `id` in its existing position. For rooms
named Office and Living room, the resulting entry could look like this:

```json
{
  "id": "mathisarends.hue",
  "target": "room:Office",
  "roomSlots": ["Office", "Living room"],
  "keys": { "expand": "/ s" }
}
```

`target` puts the office first in the panel. `roomSlots` pairs room names or
bridge IDs with the keys in `keys.rooms`, in order (by default `1`, `2`, …).
With a nonempty list, only listed rooms get direct keys. An empty string
reserves a slot. A missing or ambiguous name leaves its key idle. Use the ID
to keep a binding when a room is renamed. Omit `roomSlots` or set it to `[]`
to follow the displayed room order again.

Open the panel and press `?` to verify the result before switching any lights.
If a chosen key is missing, check the action table above for an existing
binding. For example, to use `j` to open scenes, set both `"down": "Down"`
and `"expand": "j"`. Actions take priority over numbered slots. Explicit
favorite slots take priority over room slots, and help uses an available key.

For a shortcut that runs a specific scene or a sequence of Hue commands,
have your agent add a [favorite](#favorites) and bind its slot in
`keys.favorites`. For changes to the panel behavior itself, the action map
lives in `src/keymap.ts` and its handlers in `ui/PanelContent.qml`. See
[Development](#development) to build and check a customized plugin.

## Global shortcuts

The widget answers IPC as `mathisarends.hue`, so Hyprland can control it
directly. A single global shortcut is enough to reach the whole panel.
Use Omarchy's keybinding list (`Super+K`) to check what is already assigned on
your machine. If `Super+Alt+H` is available, add this line to
`~/.config/hypr/bindings.lua`:

```lua
o.bind("SUPER + ALT + H", "Hue panel", "omarchy-shell mathisarends.hue toggle")
```

| Method | What it does |
| --- | --- |
| `toggle`, `open`, `close` | the panel (`show` and `hide` work too) |
| `allOff`, `allOn` | every light |
| `toggleTarget` | switch the bar icon's target on or off |
| `brighten <n>`, `dim <n>` | change the target's brightness by n % (default: `step`) |
| `scene <name>` | activate a scene, by name or as `Room/Scene` |
| `favorite <label>` | run a favorite by its label |
| `refresh` | read everything from the bridge again |
| `state` | the target's state as JSON, for scripts |

Use the plain command form shown above. The `{ ipc = "…" }` shorthand splits at
the first dot, which doesn't fit this plugin's id.

## Favorites

Favorites live in `~/.config/omarchy/hue/favorites.conf`. Press `e` in the
panel to open the file; it is created with examples the first time. Saving the
file updates the panel immediately.

```ini
# Label = huego arguments; separate several commands with ;
Good night = home update --off -t 10
Movie      = scene activate "Living room/Dimmed" -t 2
Focus      = room update Office -b 100 ; room update Office --temperature 5000
Warm desk  = light update "Desk Lamp" --color warm_white -b 60
```

Anything huego can do works here, see `huego --help`. The first nine favorites
use Alt + `1` through Alt + `9`. Previously configured favorite keys take precedence over room slots.

## Settings

Set these on the widget's entry in `~/.config/omarchy/shell.json`, or in the
bar's widget settings.

| Setting | Default | |
| --- | --- | --- |
| `target` | `home` | what the bar icon controls: `home`, `room:<name>` or `zone:<name>` |
| `step` | `5` | brightness step for scroll, arrow keys and IPC (1 to 25) |
| `transition` | `0` | fade time in seconds; 0 uses the bridge default |
| `showPercent` | `false` | show the brightness next to the icon |
| `showZones` | `false` | include zone dimmers between the rooms and the whole home |
| `showHints` | `true` | show the key hint line |
| `favoritesFile` | `""` | another favorites file |
| `huego` | `huego` | name or path of the huego binary |
| `keys` | `{}` | key overrides, see [Changing keys](#changing-keys) |
| `roomSlots` | `[]` | room names or IDs assigned to successive room keys |

```jsonc
{
  "id": "mathisarends.hue",
  "target": "room:Office",
  "step": 10,
  "showPercent": true
}
```

## How it works

omarchy-shell plugins are QML, so that is what the panel is made of. The
logic is written in TypeScript (`src/`) and bundled into one QML JavaScript
library, `lib/hue.js`.

All Hue traffic goes through huego. The widget:
- runs short commands like `huego room list --json`;
- keeps one `huego events --json` stream open for live updates;
- reads huego's exit codes to tell "not installed", "not paired" and "unreachable" apart.

With several monitors, one instance talks to the bridge and shares its
state with the others.

```
Panel.qml           settings, bar icon, panel
ui/HueBridge.qml    runs huego, holds the bridge state
ui/PanelContent.qml the panel and its keys
ui/*.qml            one file per part of the panel
src/*.ts            parsing, commands, keymap, cursor; tested with node --test
i18n/*.json         translations
```

## Development

You need Node 24.

```sh
npm install
npm run build   # src/*.ts  ->  lib/hue.js
npm run check   # types, lint, tests, and that lib/hue.js is up to date
```

Edit `src/`, never `lib/hue.js` directly. `lib/hue.js` is committed because
`omarchy plugin add` installs straight from git. The lint enforces braces on
every block, in TypeScript and in QML.

To try local changes, add the repo folder as a plugin:

```sh
omarchy plugin add ~/code/omarchy-hue
```

## License

[MIT](LICENSE)
