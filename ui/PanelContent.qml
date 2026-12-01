import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Ui
import "../lib/hue.js" as Hue

HueKeys {
  id: content
  required property var widget
  readonly property var bridge: widget.bridge
  readonly property var cursor: widget.cursor
  readonly property var stop: cursor.current.split(":")
  readonly property string kind: stop[0]
  readonly property var group: bridge.connected ? bridge.groupFor(kind, stop[1] || "") : null

  // Keep the picker attached to its original group across live room updates.
  property string sceneKey: ""
  readonly property var sceneStop: sceneKey.split(":")
  readonly property var sceneGroup: sceneStop.length === 2 && bridge.connected
    ? bridge.groupFor(sceneStop[0], sceneStop[1]) : null
  onSceneGroupChanged: {
    if (!sceneGroup && sceneKey) {
      closeScenes()
    }
  }

  keymap: widget.keymap
  property bool showingHelp: false
  Keys.enabled: !picker.active && !showingHelp
  implicitHeight: showingHelp ? helpView.item?.implicitHeight || column.implicitHeight
    : Math.max(column.implicitHeight, picker.item?.implicitHeight || 0)
  anchors.fill: parent

  function openScenes(kind, group) {
    if (group && (kind === "room" || kind === "zone")) {
      sceneKey = Hue.groupKey(kind, group.id)
      cursor.hover(sceneKey)
    }
  }
  function closeScenes() {
    sceneKey = ""
    forceActiveFocus()
  }
  function cycleScene(direction) {
    if (!group || kind === "home") {
      return
    }
    const scenes = Hue.scenesFor(bridge.scenes, group.name)
    const active = scenes.find(scene => bridge.sceneActive(kind, group, scene))
    const next = Hue.nextScene(scenes, active?.id || "", direction)
    if (next) {
      bridge.activateScene(kind, group, next)
    }
  }
  function toggleRow(kind, group) {
    if (bridge.connected && group) {
      cursor.hover(Hue.groupKey(kind, group.id))
      bridge.togglePower(kind, group)
    }
  }

  onFavoriteRequested: function(index) { widget.runFavorite(index) }
  onRoomRequested: function(index) {
    const id = widget.roomSlotIds[index]
    if (id) {
      toggleRow("room", bridge.groupFor("room", id))
    }
  }
  onCloseRequested: widget.close()
  onTabRequested: function(direction) { widget.switchPanel(direction) }
  onActionRequested: function(action) {
    switch (action) {
    case "down": cursor.step(1); break
    case "up": cursor.step(-1); break
    case "first": cursor.hover(cursor.stops[0] || ""); break
    case "last": cursor.hover(cursor.stops[cursor.stops.length - 1] || ""); break
    case "left":
    case "right":
      if (group) {
        bridge.nudge(kind, group, (action === "right" ? 1 : -1) * widget.step)
      } else {
        cursor.step(action === "right" ? 1 : -1)
      }
      break
    case "activate":
      if (kind === "status") {
        widget.runSetupAction(Number(stop[1]))
      } else {
        toggleRow(kind, group)
      }
      break
    case "expand": openScenes(kind, group); break
    case "previousScene": cycleScene(-1); break
    case "nextScene": cycleScene(1); break
    case "toggleHome": toggleRow("home", bridge.home); break
    case "close": widget.close(); break
    case "allOff": widget.allOff(); break
    case "allOn": widget.allOn(); break
    case "refresh": bridge.refresh(true); break
    case "editFavorites": widget.editFavorites(); break
    case "help": showingHelp = true; break
    }
  }

  function reveal(item) {
    const flick = scrollArea.contentItem
    if (!item || !flick || !flick.contentItem) {
      return
    }
    const top = item.mapToItem(flick.contentItem, 0, 0).y
    if (top < flick.contentY) {
      flick.contentY = top
    } else if (top + item.height > flick.contentY + flick.height) {
      flick.contentY = top + item.height - flick.height
    }
  }

  Controls.ScrollView {
    id: scrollArea
    anchors.fill: parent
    visible: !content.showingHelp
    enabled: !picker.active
    clip: true
    Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff
    Column {
      id: column
      width: scrollArea.availableWidth
      spacing: Style.spacing.md
      HeroHeader { widget: content.widget }
      HueText {
        widget: content.widget
        visible: text !== ""
        text: content.bridge.lastError
        color: widget.urgent
        wrapMode: Text.Wrap
        width: parent.width
      }
      SetupCard {
        widget: content.widget
        visible: !content.bridge.connected && content.bridge.status !== "loading"
      }
      Repeater {
        model: content.bridge.connected ? content.widget.panelRooms.length : 0
        GroupRow {
          required property int index
          widget: content.widget
          kind: "room"
          group: widget.panelRooms[index]
          shortcut: Hue.roomKeyLabel(widget.keymap, widget.roomSlotIds, group?.id || "")
          onScenesRequested: content.openScenes(kind, group)
        }
      }
      PanelSectionHeader {
        visible: content.bridge.connected && content.widget.panelZones.length > 0
        text: content.widget.t("section.zones")
        foreground: content.widget.fg
        fontFamily: content.widget.fontFamily
      }
      Repeater {
        model: content.bridge.connected ? content.widget.panelZones.length : 0
        GroupRow {
          required property int index
          widget: content.widget
          kind: "zone"
          group: widget.panelZones[index]
          onScenesRequested: content.openScenes(kind, group)
        }
      }
      PanelSeparator {
        visible: content.bridge.connected
        foreground: content.widget.fg
      }
      GroupRow {
        visible: content.bridge.connected
        widget: content.widget
        kind: "home"
        group: content.bridge.home
        shortcut: Hue.keyLabel(widget.keymap, "toggleHome")
      }
      Item {
        id: hints
        visible: content.bridge.connected && content.widget.showHints
        width: parent.width
        implicitHeight: Math.max(cycleHint.implicitHeight, choose.implicitHeight)
        readonly property string cycleKeys: ["previousScene", "nextScene"]
          .map(action => Hue.keyLabel(content.keymap, action).replace("Shift+", "⇧").replace("Left", "←").replace("Right", "→"))
          .filter(key => key !== "").join("/")
        HueText {
          id: cycleHint
          widget: content.widget
          anchors.left: parent.left
          anchors.right: choose.left
          anchors.verticalCenter: parent.verticalCenter
          readonly property string helpKey: Hue.keyLabel(content.keymap, "help")
          text: (choose.visible && hints.cycleKeys ? hints.cycleKeys + " " + widget.t("hint.cycle") : widget.t("hint.gestures"))
            + (helpKey ? "   " + helpKey + " " + widget.t("help.title") : "")
          font.pixelSize: Style.font.bodySmall
          wrapMode: Text.Wrap
          dim: true
        }
        Button {
          id: choose
          visible: content.kind === "room" || content.kind === "zone"
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: content.widget.t("section.scenes")
          iconText: Hue.keyLabel(content.keymap, "expand")
          foreground: content.widget.fg
          fontFamily: content.widget.fontFamily
          fontSize: Style.font.bodySmall
          bordered: true
          onClicked: content.openScenes(content.kind, content.group)
        }
      }
    }
  }

  Loader {
    id: helpView
    anchors.fill: parent
    active: content.showingHelp
    focus: active
    sourceComponent: ShortcutHelp {
      widget: content.widget
      onDismissed: {
        content.showingHelp = false
        content.forceActiveFocus()
      }
    }
  }

  Loader {
    id: picker
    anchors.fill: parent
    active: !!content.sceneGroup
    focus: active
    sourceComponent: ScenePicker {
      widget: content.widget
      roomName: content.sceneGroup?.name || ""
      entries: Hue.scenesFor(content.bridge.scenes, roomName)
      activeId: entries.find(scene => content.bridge.sceneActive(content.sceneStop[0], content.sceneGroup, scene))?.id || ""
      onDismissed: content.closeScenes()
      onChosen: function(scene) {
        content.bridge.activateScene(content.sceneStop[0], content.sceneGroup, scene)
        content.closeScenes()
      }
    }
  }
}
