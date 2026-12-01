import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Ui
import "../lib/hue.js" as Hue

Item {
  id: help
  required property var widget
  signal dismissed()
  implicitHeight: header.height + Style.spacing.md + Math.min(list.contentHeight, Style.space(440))

  readonly property var rows: {
    const map = widget.keymap
    const entries = []
    for (const action of Object.keys(Hue.DEFAULT_KEYS)) {
      const keys = Object.keys(map.actions).filter(key => map.actions[key] === action).map(Hue.displayKey)
      if (action === "close") {
        keys.push("Esc")
      }
      if (keys.length) {
        entries.push({ label: widget.t("key." + action), keys: [...new Set(keys)].join(" / ") })
      }
    }
    for (const [key, index] of Object.entries(map.rooms)) {
      const room = widget.panelRooms.find(room => room.id === widget.roomSlotIds[index])
      if (room) {
        entries.push({ label: room.name, keys: Hue.displayKey(key) })
      }
    }
    for (const [key, index] of Object.entries(map.favorites)) {
      const favorite = widget.favorites.entries[index]
      if (favorite) {
        entries.push({ label: favorite.label, keys: Hue.displayKey(key) })
      }
    }
    entries.push({ label: widget.t("help.panels"), keys: "Tab / Shift+Tab" })
    return entries
  }

  Component.onCompleted: forceActiveFocus()
  Keys.onPressed: function(event) {
    const binding = Hue.lookupKey(widget.keymap, Hue.keyOfEvent(event.key, event.text, event.modifiers))
    if (event.key === Qt.Key_Escape || binding.action === "help" || binding.action === "close") {
      if (!event.isAutoRepeat) {
        dismissed()
      }
    } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
      widget.switchPanel(event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier) ? -1 : 1)
    } else if (event.key === Qt.Key_Down || binding.action === "down") {
      list.currentIndex = Math.min(list.count - 1, list.currentIndex + 1)
    } else if (event.key === Qt.Key_Up || binding.action === "up") {
      list.currentIndex = Math.max(0, list.currentIndex - 1)
    }
    event.accepted = true
  }

  Item {
    id: header
    width: parent.width
    height: Math.max(title.implicitHeight, back.implicitHeight)
    PanelSectionHeader {
      id: title
      anchors.left: parent.left
      anchors.right: back.left
      anchors.verticalCenter: parent.verticalCenter
      text: help.widget.t("help.title")
      foreground: help.widget.fg
      fontFamily: help.widget.fontFamily
    }
    Button {
      id: back
      anchors.right: parent.right
      text: help.widget.t("help.back")
      iconText: "Esc"
      foreground: help.widget.fg
      fontFamily: help.widget.fontFamily
      onClicked: help.dismissed()
    }
  }

  ListView {
    id: list
    anchors.top: header.bottom
    anchors.topMargin: Style.spacing.md
    anchors.bottom: parent.bottom
    width: parent.width
    clip: true
    model: help.rows
    currentIndex: 0
    Controls.ScrollBar.vertical: Controls.ScrollBar {}
    delegate: Item {
      required property var modelData
      width: list.width - Style.spacing.md
      height: Math.max(label.implicitHeight, binding.implicitHeight) + Style.spacing.sm
      HueText {
        id: label
        widget: help.widget
        width: parent.width * 0.53
        text: modelData.label
        wrapMode: Text.Wrap
      }
      HueText {
        id: binding
        widget: help.widget
        anchors.left: label.right
        anchors.leftMargin: Style.spacing.sm
        anchors.right: parent.right
        horizontalAlignment: Text.AlignRight
        wrapMode: Text.Wrap
        text: modelData.keys
        dim: true
      }
    }
  }
}
