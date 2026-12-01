import QtQuick
import QtQuick.Controls as Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Item {
  id: picker
  required property var widget
  required property string roomName
  required property var entries
  required property string activeId
  signal chosen(var scene)
  signal dismissed()

  readonly property string query: search.text.trim().toLocaleLowerCase()
  readonly property var matches: entries.filter(scene => scene.name.toLocaleLowerCase().includes(query))
  property string highlighted: ""
  readonly property int index: Math.max(0, matches.findIndex(scene => scene.id === highlighted))
  implicitHeight: card.implicitHeight

  function move(direction) {
    if (matches.length > 0) {
      highlighted = matches[(index + direction + matches.length) % matches.length].id
    }
  }
  function choose() {
    if (matches[index]) {
      chosen(matches[index])
    }
  }
  Component.onCompleted: {
    highlighted = activeId
    search.forceActiveFocus()
  }

  Rectangle {
    anchors.fill: parent
    color: Qt.alpha(Commons.Color.background, 0.82)
    MouseArea {
      anchors.fill: parent
      onClicked: picker.dismissed()
      onWheel: function(event) { event.accepted = true }
    }
  }
  Rectangle {
    id: card
    anchors.centerIn: parent
    readonly property int pad: Style.spacing.popupPadding
    width: Math.min(parent.width, Style.space(310))
    // Measure the desired list independently of the compositor's height cap.
    implicitHeight: 2 * pad + heading.implicitHeight + roomTitle.implicitHeight + search.implicitHeight
      + Math.min(list.count, 5) * list.rowHeight + footer.implicitHeight
      + (empty.visible ? empty.implicitHeight : 0) + details.spacing * 4
    height: Math.min(implicitHeight, parent.height)
    clip: true
    color: Commons.Color.background
    radius: Style.cornerRadius
    border.color: picker.widget.fg
    MouseArea { anchors.fill: parent }

    Column {
      id: details
      x: card.pad
      y: card.pad
      width: card.width - 2 * card.pad
      spacing: Style.spacing.md
      PanelSectionHeader {
        id: heading
        text: picker.widget.t("section.scenes")
        foreground: picker.widget.fg
        fontFamily: picker.widget.fontFamily
      }
      HueText {
        id: roomTitle
        widget: picker.widget
        width: parent.width
        text: picker.roomName
        font.pixelSize: Style.font.heading
        elide: Text.ElideRight
      }
      Controls.TextField {
        id: search
        width: parent.width
        placeholderText: picker.widget.t("scenes.search")
        Accessible.name: placeholderText
        font.family: picker.widget.fontFamily
        font.pixelSize: Style.font.body
        color: picker.widget.fg
        placeholderTextColor: picker.widget.muted
        selectionColor: Commons.Color.accent
        selectedTextColor: Commons.Color.background
        background: Rectangle {
          color: Style.normalFillFor(picker.widget.fg, Commons.Color.accent)
          border.color: Commons.Color.accent
          radius: Style.cornerRadius
        }
        onTextChanged: picker.highlighted = ""
        Keys.onDownPressed: picker.move(1)
        Keys.onUpPressed: picker.move(-1)
        Keys.onReturnPressed: picker.choose()
        Keys.onEnterPressed: picker.choose()
        Keys.onEscapePressed: picker.dismissed()
        Keys.onTabPressed: picker.widget.switchPanel(1)
        Keys.onBacktabPressed: picker.widget.switchPanel(-1)
      }
      ListView {
        id: list
        readonly property int rowHeight: Style.spacing.popupRowHeight
        width: parent.width
        height: Math.min(count * rowHeight, 5 * rowHeight, Math.max(rowHeight,
          picker.height - 2 * card.pad - y - footer.implicitHeight - details.spacing))
        clip: true
        model: picker.matches.length
        currentIndex: picker.index
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar {}
        delegate: CursorSurface {
          id: choice
          required property int index
          readonly property var scene: picker.matches[index]
          width: list.width
          height: list.rowHeight
          foreground: picker.widget.fg
          hasCursor: index === picker.index
          current: !!scene && scene.id === picker.activeId
          HueText {
            widget: picker.widget
            anchors.fill: parent
            leftPadding: Style.spacing.lg
            rightPadding: Style.space(28)
            verticalAlignment: Text.AlignVCenter
            text: choice.scene?.name || ""
            elide: Text.ElideRight
          }
          HueText {
            widget: picker.widget
            text: "✓"
            color: Commons.Color.accent
            anchors.right: parent.right
            anchors.rightMargin: Style.spacing.lg
            anchors.verticalCenter: parent.verticalCenter
            visible: choice.current
          }
          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onPositionChanged: picker.highlighted = choice.scene.id
            onClicked: picker.chosen(choice.scene)
          }
        }
      }
      HueText {
        id: empty
        widget: picker.widget
        visible: !picker.matches.length
        text: widget.t(picker.entries.length ? "scenes.noMatch" : "scenes.none")
        dim: true
      }
      HueText {
        id: footer
        widget: picker.widget
        width: parent.width
        text: widget.t("scenes.keys")
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.Wrap
        dim: true
      }
    }
  }
}
