# Configure the Hue panel

Edit the `mathisarends.hue` entry under `bar.layout` in
`~/.config/omarchy/shell.json`. If the entry is a string, replace it in place
with an object. For example, to put Office first, bind it to `1` and use `/`
for scene search, use the following entry.

```json
{
  "id": "mathisarends.hue",
  "target": "room:Office",
  "roomSlots": ["Office", "Living room"],
  "keys": { "expand": "/ s" }
}
```

## Settings

| Setting | Default | Effect |
| --- | --- | --- |
| `target` | `home` | Bar icon controls the whole home, `room:<name>` or `zone:<name>`. A target room appears first. |
| `roomSlots` | `[]` | Assign room names or bridge IDs to the room keys in order. |
| `step` | `5` | Brightness change in percentage points per scroll or key press (1–25). |
| `transition` | `0` | Fade time in seconds. Zero uses the bridge default. |
| `showPercent` | `false` | Show brightness beside the bar icon. |
| `showZones` | `false` | Show zone dimmers between the rooms and the whole home. |
| `showHints` | `true` | Show shortcut hints at the bottom of the panel. |
| `favoritesFile` | `""` | Override the default favorites file. |
| `huego` | `huego` | Command name or path to the huego binary. |
| `keys` | `{}` | Override individual shortcuts. |

By default, room keys follow the displayed order. With `roomSlots`, only listed
rooms get keys. An empty string reserves a slot. Missing or ambiguous names
leave their keys idle. Use `huego room list --json` to find an ID that will
survive a rename.

## Keys

Press `?` in the panel to see the bindings for your setup. Each value in
`keys` is a space-separated list. For rooms and favorites, each key maps to
one slot. Set a value to `""` to disable it.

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

Use single characters, arrow keys, `Home`, `End`, `PageUp`, `PageDown`,
`Return`, `Enter`, `Space`, `Backspace`, `Delete`, `Insert` or `F1`–`F12`.
The modifiers are `ctrl+`, `alt+`, `super+` and `shift+`. Uppercase letters
include Shift. Escape closes the panel and Tab switches panels.

To reuse a key, release its old binding first. For example, set
`"down": "Down"` and `"expand": "j"` to open scenes with `j`. Actions take
priority over room and favorite slots. Explicit favorite bindings take
priority over room slots, and help uses an available key.

## Favorites

Press `e` to edit `~/.config/omarchy/hue/favorites.conf`. Each line gives a
label and the arguments you would pass to huego. Saving reloads the file.
Alt + 1 through Alt + 9 run the first nine entries in order.

```ini
Good night = home update --off -t 10
Movie = scene activate "Living room/Dimmed" -t 2
Focus = room update Office -b 100 ; room update Office --temperature 5000
```

## Global shortcuts

To open the panel from anywhere, pick a free shortcut (`Super+K` lists your
Omarchy bindings) and add it to `~/.config/hypr/bindings.lua`.

```lua
o.bind("SUPER + ALT + H", "Hue panel", "omarchy-shell mathisarends.hue toggle")
```

Use `omarchy-shell mathisarends.hue <method>` in scripts or bindings.
The Lua `ipc` shorthand splits the plugin ID at its first dot.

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
