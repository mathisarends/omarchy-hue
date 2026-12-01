import QtQuick
import qs.Commons
import "../lib/hue.js" as Hue

Item {
  id: header
  required property var widget
  readonly property var rooms: widget.bridge.rooms
  readonly property int lit: rooms.filter(room => widget.bridge.live("room", room).on).length

  width: parent.width
  implicitHeight: Math.max(title.implicitHeight, summary.implicitHeight)
  HueText {
    id: title
    widget: header.widget
    text: Hue.Glyph.bulb + "  " + widget.t("title")
    font.pixelSize: Style.font.heading
    anchors.verticalCenter: parent.verticalCenter
  }
  HueText {
    id: summary
    widget: header.widget
    text: widget.bridge.connected ? widget.tn("meta.roomsOn", header.rooms.length)
      .arg(widget.number(header.lit)).arg(widget.number(header.rooms.length))
      : (widget.bridge.status === "loading" ? widget.t("meta.loading") : "")
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    font.pixelSize: Style.font.bodySmall
    dim: true
  }
}
