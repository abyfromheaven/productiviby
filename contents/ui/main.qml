import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    // === KONFIGURASI EVENT ===
    property string eventName: "Target Rilis Proyek"
    property date startDate: new Date("2026-12-01T00:00:00")
    property date targetDate: new Date("2026-12-31T23:59:59")
    // =========================

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Layout.minimumWidth: contentCol.implicitWidth + 44
    Layout.minimumHeight: contentCol.implicitHeight + 40
    implicitWidth: contentCol.implicitWidth + 44
    implicitHeight: contentCol.implicitHeight + 40

    property int daysLeft: 0
    property real remainingRatio: 1.0
    property bool isFinished: false

    function updateCountdown() {
        var now = new Date();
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

        if (totalDuration > 0) {
            remainingRatio = Math.max(0.0, Math.min(1.0, diff / totalDuration));
        } else {
            remainingRatio = 0.0;
        }
    }

    // Interval dinaikkan ke 1 jam (3.600.000 ms) karena tampilan hanya satuan hari
    Timer {
        interval: 3600000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateCountdown()
    }

    // Card Dark Glassy
    Rectangle {
        id: card
        anchors.fill: parent
        radius: 26
        border.width: 0

        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.rgba(0.11, 0.12, 0.15, 0.58) }
            GradientStop { position: 0.5; color: Qt.rgba(0.06, 0.07, 0.09, 0.45) }
            GradientStop { position: 1.0; color: Qt.rgba(0.04, 0.05, 0.07, 0.55) }
        }

        // Lapisan kilau optik tipis (frosted sheen)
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

        ColumnLayout {
            id: contentCol
            anchors.centerIn: parent
            spacing: 14

            // 1. Event Name
            Text {
                id: titleLabel
                text: root.eventName
                color: Qt.rgba(1, 1, 1, 0.94)
                font.pixelSize: 15
                font.weight: Font.DemiBold
                Layout.alignment: Qt.AlignHCenter
            }

            // 2. Lingkaran Progress Vektor GPU + Teks Hari
            Item {
                id: ringContainer
                property int dynamicDiameter: Math.max(108, daysText.implicitWidth + 44)
                Layout.preferredWidth: dynamicDiameter
                Layout.preferredHeight: dynamicDiameter
                Layout.alignment: Qt.AlignHCenter

                // QtQuick.Shapes merender lengkungan langsung sebagai geometri di GPU
                Shape {
                    id: ringShape
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    property real lineWidth: 6.5
                    property real radius: (width / 2) - lineWidth
                    property real centerX: width / 2
                    property real centerY: height / 2

                    // Track lingkaran latar belakang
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

                    // Progress arc sisa hari
                    ShapePath {
                        fillColor: "transparent"
                        strokeColor: root.remainingRatio > 0 ? Qt.rgba(1, 1, 1, 0.95) : "transparent"
                        strokeWidth: ringShape.lineWidth
                        capStyle: ShapePath.RoundCap

                        PathAngleArc {
                            centerX: ringShape.centerX
                            centerY: ringShape.centerY
                            radiusX: ringShape.radius
                            radiusY: ringShape.radius
                            startAngle: -90
                            sweepAngle: 360 * root.remainingRatio
                        }
                    }
                }

                Text {
                    id: daysText
                    anchors.centerIn: parent
                    text: root.isFinished ? "0H" : root.daysLeft + "H"
                    color: "#FFFFFF"
                    font.pixelSize: 26
                    font.weight: Font.Bold
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}

