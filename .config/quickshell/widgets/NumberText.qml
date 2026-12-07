import QtQuick
import qs

// Clocks, temperatures and stats: Space Grotesk with tabular figures, 15px semibold unless overridden
Text {
    // Use this, not font.weight: the variable font has no named semibold, and with font.weight set
    // Qt settles for the named medium and ignores the weight axis
    property int weight: Font.DemiBold

    color: Theme.text
    font.family: Theme.numberFont
    font.pixelSize: 15
    font.features: { "tnum": 1 }
    font.variableAxes: ({ "wght": weight })
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
}
