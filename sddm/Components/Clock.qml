import QtQuick 2.15
import SddmComponents 2.0

Clock {
  id: time
  color: config.CustomBackground == "true" ? "#ffffff" : config.foreground
  timeFont.family: config.Font
  dateFont.family: config.Font
  anchors {
    margins: 10
    top: parent.top
    left: parent.left
    right: parent.right
  }
}
