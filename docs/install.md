# Manual installation

1. Install huego, pinned to [v0.3.0](https://github.com/mathisarends/huego/releases/tag/v0.3.0).
   Use either the release binary:

   ```sh
   curl -fsSL -o /tmp/huego.tar.gz \
     https://github.com/mathisarends/huego/releases/download/v0.3.0/huego_linux_amd64.tar.gz
   tar -xzf /tmp/huego.tar.gz -C /tmp huego
   install -Dm755 /tmp/huego ~/.local/bin/huego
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
   omarchy plugin add https://github.com/mathisarends/omarchy-hue --enable
   ```

If huego is missing or the bridge isn't paired yet, the panel tells you and
offers an **Install huego** or **Pair bridge** button.

## Updating from huego v0.2.0

Run the installer in the [README](../README.md#install) to update both the
plugin and huego. If you have older favorites, change their commands as shown
below. Existing `scene activate` commands still work.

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
