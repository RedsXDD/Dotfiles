import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
  implicitHeight: rebootButton.height
  implicitWidth: rebootButton.width
  Button {
    id: rebootButton
    height: inputHeight
    width: inputHeight
    hoverEnabled: true
    icon {
      source: Qt.resolvedUrl("../assets/reboot.svg")
      height: height
      width: width
      color: config.foreground
    }
    background: Rectangle {
      id: rebootButtonBackground
      color: config.CustomBackground == "true" ? config.background : config.color8
      radius: 3
    }
    states: [
      State {
        name: "hovered"
        when: rebootButton.hovered
        PropertyChanges {
          target: rebootButtonBackground
          color: config.color1
        }
        PropertyChanges {
          target: rebootButton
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
    onClicked: sddm.reboot()
  }
}
