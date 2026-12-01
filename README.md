# Hue for Omarchy

Click the bulb in your Omarchy bar to control your Philips Hue lights. Each
room has a dimmer and a scene picker. Changes made in the Hue app or at a
wall switch show up in the panel through [huego](https://github.com/mathisarends/huego).

<p align="center">
  <img src="docs/hue-panel.png" width="430" alt="Hue panel showing dimmers for Office, Living room, Bedroom and the whole home.">
  <br>
  <em>Native panel with example rooms in the Nord theme.</em>
  <br>
  <a href="docs/hue-demo.html">Browser demo</a> · Choose “Download raw file” and open it locally.
</p>

## Install

Run this on your Omarchy machine to install the widget and huego v0.3.0.

```sh
curl -fsSL https://raw.githubusercontent.com/mathisarends/omarchy-hue/main/install.sh | bash
```

On first use, click the bulb. If the panel asks you to pair, press the link
button on your Hue Bridge and choose **Pair bridge**. Run the same installer
again to update. [Manual install and upgrades](docs/install.md)

## Using the panel

| Action | Mouse | Keyboard |
| --- | --- | --- |
| Switch a room on or off | Click its row | Select with ↑/↓ and press Enter |
| Adjust brightness | Drag across the row | Press ←/→ to dim or brighten |
| Choose a scene | Click the scene name beside the room | Press `s`, type a name and press Enter |
| Switch the whole home | Click the last row | Press `0` |

Scroll over the bar icon to adjust brightness, right-click to switch the
lights on or off, or middle-click for all off. Press `?` inside the panel
to see all your shortcuts.

[Settings, favorites and shortcuts](docs/configuration.md) · [Development](docs/development.md) · [MIT license](LICENSE)
