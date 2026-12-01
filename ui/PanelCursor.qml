import QtQuick
import "../lib/hue.js" as Hue

QtObject {
  id: cursor

  property var stops: []
  property string selected: ""
  readonly property string current: stops.includes(selected) ? selected : (stops[0] || "")

  function at(id) { return current === id }
  function hover(id) { selected = id }
  function step(direction) { selected = Hue.stepStop(stops, current, direction) }

  onStopsChanged: {
    if (!stops.includes(selected)) {
      selected = ""
    }
  }
}
