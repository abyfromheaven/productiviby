import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid

Rectangle {
    id: card
    radius: 26
    border.width: 0

    gradient: Gradient {
        orientation: Gradient.Vertical
        GradientStop { position: 0.0; color: Qt.rgba(0.11, 0.12, 0.15, 0.58) }
        GradientStop { position: 0.5; color: Qt.rgba(0.06, 0.07, 0.09, 0.45) }
        GradientStop { position: 1.0; color: Qt.rgba(0.04, 0.05, 0.07, 0.55) }
    }

    Rectangle {
        anchors.fill: parent
        radius: 26
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.07) }
            GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0.01) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.10) }
        }
    }

    property string eventName: Plasmoid.configuration.eventName || "Target Rilis Proyek"
    property string startDateStr: Plasmoid.configuration.startDate || "2026-12-01"
    property string targetDateStr: Plasmoid.configuration.targetDate || "2026-12-31"

    property int daysLeft: 0
    property real remainingRatio: 1.0
    property bool isFinished: false

    function parseLocalDate(str, endOfDay) {
        var parts = str.split("-");
        if (parts.length === 3) {
            return new Date(
                parseInt(parts[0]),
                parseInt(parts[1]) - 1,
                parseInt(parts[2]),
                endOfDay ? 23 : 0,
                endOfDay ? 59 : 0,
                endOfDay ? 59 : 0
            );
        }
        return new Date();
    }

    function updateCountdown() {
        var now = new Date();
        var startDate = parseLocalDate(startDateStr, false);
        var targetDate = parseLocalDate(targetDateStr, true);
        var diff = targetDate - now;
        var totalDuration = targetDate - startDate;

        if (diff <= 0) {
            isFinished = true;
            daysLeft = 0;
            remainingRatio = 0.0;
            return;
        }

        isFinished = false;
        daysLeft = Math.ceil(diff / (1000 * 60 * 60 * 24));
        remainingRatio = totalDuration > 0 ? Math.max(0.0, Math.min(1.0, diff / totalDuration)) : 0.0;
    }

    onStartDateStrChanged: updateCountdown()
    onTargetDateStrChanged: updateCountdown()

    Timer {
        interval: 3600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: card.updateCountdown()
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 14

        Text {
            text: card.eventName
            color: Qt.rgba(1, 1, 1, 0.94)
            font.pixelSize: 15
            font.weight: Font.DemiBold
            Layout.alignment: Qt.AlignHCenter
        }

        Item {
            property int dynamicDiameter: Math.max(108, daysText.implicitWidth + 44)
            Layout.preferredWidth: dynamicDiameter
            Layout.preferredHeight: dynamicDiameter
            Layout.alignment: Qt.AlignHCenter

            Shape {
                id: ringShape
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                property real lineWidth: 6.5
                property real radius: (width / 2) - lineWidth
                property real centerX: width / 2
                property real centerY: height / 2

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Qt.rgba(1, 1, 1, 0.14)
                    strokeWidth: ringShape.lineWidth

                    PathAngleArc {
                        centerX: ringShape.centerX
                        centerY: ringShape.centerY
                        radiusX: ringShape.radius
                        radiusY: ringShape.radius
                        startAngle: 0
                        sweepAngle: 360
                    }
                }

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: card.remainingRatio > 0 ? Qt.rgba(1, 1, 1, 0.95) : "transparent"
                    strokeWidth: ringShape.lineWidth
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: ringShape.centerX
                        centerY: ringShape.centerY
                        radiusX: ringShape.radius
                        radiusY: ringShape.radius
                        startAngle: -90
                        sweepAngle: 360 * card.remainingRatio
                    }
                }
            }

            Text {
                id: daysText
                anchors.centerIn: parent
                text: card.isFinished ? "0H" : card.daysLeft + "H"
                color: "#FFFFFF"
                font.pixelSize: 26
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
            }
        }
    }
}

