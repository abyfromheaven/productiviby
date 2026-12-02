import QtQuick
import QtQuick.Layouts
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

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateCountdown()
    }

    // Card Dark Glassy tanpa outline putih
    Rectangle {
        id: card
        anchors.fill: parent
        radius: 26
        border.width: 0

        // Gradasi kaca gelap (lebih transparan di tengah/bawah agar wallpaper tembus lembut)
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: Qt.rgba(0.11, 0.12, 0.15, 0.58) }
            GradientStop { position: 0.5; color: Qt.rgba(0.06, 0.07, 0.09, 0.45) }
            GradientStop { position: 1.0; color: Qt.rgba(0.04, 0.05, 0.07, 0.55) }
        }

        // Lapisan kilau optik tipis (frosted sheen) di bagian atas kartu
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

            // 2. Lingkaran Progress + Teks Hari di Tengah
            Item {
                id: ringContainer
                property int dynamicDiameter: Math.max(108, daysText.implicitWidth + 44)
                Layout.preferredWidth: dynamicDiameter
                Layout.preferredHeight: dynamicDiameter
                Layout.alignment: Qt.AlignHCenter

                Canvas {
                    id: ringCanvas
                    anchors.fill: parent
                    antialiasing: true

                    property real ratio: root.remainingRatio
                    onRatioChanged: requestPaint()
                    onWidthChanged: requestPaint()

                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();

                        var centerX = width / 2;
                        var centerY = height / 2;
                        var lineWidth = 6.5;
                        var radius = (width / 2) - lineWidth;

                        // Track lingkaran latar belakang
                        ctx.beginPath();
                        ctx.arc(centerX, centerY, radius, 0, 2 * Math.PI);
                        ctx.lineWidth = lineWidth;
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.14)";
                        ctx.stroke();

                        // Progress arc sisa hari (menyusut)
                        if (ratio > 0) {
                            var startAngle = -Math.PI / 2;
                            var endAngle = startAngle + (2 * Math.PI * ratio);

                            ctx.beginPath();
                            ctx.arc(centerX, centerY, radius, startAngle, endAngle);
                            ctx.lineWidth = lineWidth;
                            ctx.lineCap = "round";
                            ctx.strokeStyle = "rgba(255, 255, 255, 0.95)";
                            ctx.stroke();
                        }
                    }
                }

                // Teks sisa hari di tengah lingkaran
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

