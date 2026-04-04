import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
  implicitHeight: sleepButton.height
  implicitWidth: sleepButton.width
  Button {
    id: sleepButton
    height: inputHeight
    width: inputHeight
    hoverEnabled: true
    icon {
      source: Qt.resolvedUrl("../assets/sleep.svg")
      height: height
      width: width
      color: config.foreground
    }
    background: Rectangle {
      id: sleepButtonBg
      color: config.CustomBackground == "true" ? config.background : config.color8
      radius: 3
    }
    states: [
      State {
        name: "hovered"
        when: sleepButton.hovered
        PropertyChanges {
          target: sleepButtonBg
          color: config.color1
        }
        PropertyChanges {
          target: sleepButton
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
    onClicked: sddm.suspend()
  }
}
