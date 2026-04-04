import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
  implicitHeight: powerButton.height
  implicitWidth: powerButton.width
  Button {
    id: powerButton
    height: inputHeight
    width: inputHeight
    hoverEnabled: true
    icon {
      source: Qt.resolvedUrl("../assets/power.svg")
      height: height
      width: width
      color: config.foreground
    }
    background: Rectangle {
      id: powerButtonBackground
      color: config.CustomBackground == "true" ? config.background : config.color8
      radius: 3
    }
    states: [
      State {
        name: "hovered"
        when: powerButton.hovered
        PropertyChanges {
          target: powerButtonBackground
          color: config.color1
        }
        PropertyChanges {
          target: powerButton
          icon.color: config.text_black
        }
      }
    ]
    transitions: Transition {
      PropertyAnimation {
        properties: "color"
        duration: 300
      }
    }
    onClicked: sddm.powerOff()
  }
}
