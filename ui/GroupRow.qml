import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../lib/hue.js" as Hue

CursorSurface {
  id: row
  required property var widget
  required property string kind
  required property var group
  property string shortcut: ""
  signal scenesRequested()

  readonly property var bridge: widget.bridge
  readonly property string key: Hue.groupKey(kind, group?.id || "")
  readonly property bool wholeHome: kind === "home"
  readonly property var live: bridge.live(kind, group)
  readonly property var scenes: !wholeHome && group ? Hue.scenesFor(bridge.scenes, group.name) : []
  readonly property var activeScene: scenes.find(scene => bridge.sceneActive(kind, group, scene))
  readonly property real fraction: live.on ? (live.brightness < 0 ? 1 : live.brightness / 100) : 0
  readonly property int inset: Style.space(10)
  width: parent.width
  implicitHeight: Math.max(Style.space(52), labels.implicitHeight + Style.space(30))
  foreground: widget.fg
  hasCursor: widget.cursor.at(key)
  onHasCursorChanged: {
    if (hasCursor) {
      widget.reveal(row)
    }
  }

  Rectangle {
    visible: row.hasCursor
    width: Style.space(2)
    height: parent.height
    color: Commons.Color.accent
  }
  Item {
    id: labels
    x: row.inset
    y: Style.space(7)
    width: parent.width - 2 * x
    implicitHeight: Math.max(name.implicitHeight, level.implicitHeight)
    HueText {
      id: digit
      widget: row.widget
      width: Math.min(implicitWidth, labels.width / 6)
      text: row.shortcut
      font.pixelSize: Style.font.bodySmall
      elide: Text.ElideRight
      anchors.verticalCenter: parent.verticalCenter
      color: row.hasCursor ? Commons.Color.accent : widget.muted
    }
    HueText {
      id: name
      widget: row.widget
      anchors.left: digit.right
      anchors.leftMargin: Style.space(10)
      anchors.right: sceneLabel.left
      anchors.rightMargin: Style.spacing.sm
      text: row.wholeHome ? widget.t("group.home") : (row.group?.name || "")
      elide: Text.ElideRight
      font.pixelSize: Style.font.title
      dim: !row.live.on
    }
    HueText {
      id: sceneLabel
      widget: row.widget
      text: row.wholeHome ? "" : ((row.activeScene?.name || widget.t("section.scenes")) + " " + Hue.Glyph.chevronRight)
      width: Math.min(implicitWidth, labels.width * 0.30)
      elide: Text.ElideRight
      font.pixelSize: Style.font.bodySmall
      anchors.right: level.left
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      dim: true
    }
    HueText {
      id: level
      widget: row.widget
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: !row.live.on ? widget.t("group.off") : (row.live.brightness < 0
        ? widget.t("group.on") : widget.number(row.live.brightness) + "%")
    }
  }
  Rectangle {
    id: rail
    anchors.left: labels.left
    anchors.leftMargin: Style.space(20)
    anchors.right: labels.right
    anchors.bottom: parent.bottom
    anchors.bottomMargin: row.inset
    height: Style.space(4)
    color: Style.selectedFillFor(row.widget.fg, Commons.Color.accent)
    Rectangle {
      width: parent.width * row.fraction
      height: parent.height
      color: row.hasCursor ? Commons.Color.accent : row.widget.fg
    }
  }
  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    property real startX
    property string pressedKey
    property bool dragging: false
    property int lastPercent: -1
    preventStealing: dragging
    function apply(x) {
      const percent = Math.max(1, Math.min(100, Math.round(100 * (x - rail.x) / rail.width)))
      if (percent !== lastPercent) {
        row.bridge.setBrightness(row.kind, row.group, percent)
        lastPercent = percent
      }
    }
    onPressed: function(mouse) {
      row.widget.cursor.hover(row.key)
      pressedKey = row.key
      startX = mouse.x
      dragging = false
      lastPercent = -1
    }
    onPositionChanged: function(mouse) {
      if ((pressedButtons & Qt.LeftButton) && pressedKey === row.key
          && (dragging || Math.abs(mouse.x - startX) >= Qt.styleHints.startDragDistance)) {
        dragging = true
        apply(mouse.x)
      }
    }
    onReleased: function(mouse) {
      if (pressedKey === row.key && contains(Qt.point(mouse.x, mouse.y))) {
        if (mouse.button === Qt.RightButton) {
          if (!row.wholeHome) {
            row.scenesRequested()
          }
        } else if (dragging) {
          apply(mouse.x)
        } else {
          row.bridge.togglePower(row.kind, row.group)
        }
      }
      dragging = false
    }
    onCanceled: dragging = false
  }
  MouseArea {
    visible: !row.wholeHome
    x: labels.x + sceneLabel.x - Style.spacing.xs
    y: 0
    width: sceneLabel.width + Style.spacing.xs * 2
    height: labels.y + labels.implicitHeight + Style.spacing.sm
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: row.scenesRequested()
  }
}
