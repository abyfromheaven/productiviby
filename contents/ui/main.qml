import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // === KONFIGURASI EVENT ===
    property string categoryLabel: "DEADLINE"
    property string eventName: "Target Rilis Proyek"
    property date startDate: new Date("2026-12-01T00:00:00") // Untuk hitung progress ring
    property date targetDate: new Date("2026-12-31T23:59:59")
    // =========================

    // Hilangkan frame bawaan KDE Plasma agar murni seperti macOS
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Layout.minimumWidth: 260
    Layout.minimumHeight: 135
    implicitWidth: 280
    implicitHeight: 145

    property int daysLeft: 0
    property string clockText: "00:00:00"
    property real progress: 0.0
    property bool isFinished: false

    function pad(num) {
        return num < 10 ? "0" + num : num.toString();
    }

    function updateCountdown() {
        var now = new Date();
        var diff = targetDate - now;
        var totalDuration = targetDate - startDate;

        if (diff <= 0) {
            isFinished = true;
            daysLeft = 0;
            clockText = "00:00:00";
            progress = 1.0;
            return;
        }

        isFinished = false;
        daysLeft = Math.floor(diff / (1000 * 60 * 60 * 24));
        var hours = Math.floor((diff / (1000 * 60 * 60)) % 24);
        var minutes = Math.floor((diff / 1000 / 60) % 60);
        var seconds = Math.floor((diff / 1000) % 60);

        clockText = pad(hours) + ":" + pad(minutes) + ":" + pad(seconds);

        if (totalDuration > 0) {
            var elapsed = now - startDate;
            progress = Math.max(0.0, Math.min(1.0, elapsed / totalDuration));
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateCountdown()
    }

    // Container utama bergaya macOS Frosted Glass
    Rectangle {
        id: card
        anchors.fill: parent
        radius: 24
        // Transparansi lembut ala widget macOS Sonoma/Sequoia
        color: Qt.rgba(1, 1, 1, 0.14)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.28)

        // Subtle inner highlight di bagian atas untuk kesan kaca premium
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: 23
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Kolom Kiri: Tipografi Utama
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 2

                // Label kecil uppercase (seperti tulisan "AUGUST" di foto)
                Text {
                    text: root.categoryLabel.toUpperCase()
                    color: Qt.rgba(1, 1, 1, 0.72)
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.2
                }

                // Nama Event
                Text {
                    text: root.eventName
                    color: "#FFFFFF"
                    font.pixelSize: 15
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Item { Layout.fillHeight: true }

                // Angka Hari Utama + Jam Detik Tabular
                RowLayout {
                    spacing: 8
                    Layout.alignment: Qt.AlignBottom

                    Text {
                        text: root.isFinished ? "SELESAI" : root.daysLeft + "h"
                        color: "#FFFFFF"
                        font.pixelSize: 32
                        font.weight: Font.Bold
                        font.features: { "tnum": 1 }
                    }

                    Text {
                        visible: !root.isFinished
                        text: root.clockText
                        color: Qt.rgba(1, 1, 1, 0.80)
                        font.pixelSize: 14
                        font.weight: Font.Medium
                        font.features: { "tnum": 1 }
                        Layout.bottomMargin: 5
                    }
                }
            }

            // Kolom Kanan: Minimalist Progress Ring (terinspirasi widget kanan di foto)
            Item {
                Layout.preferredWidth: 58
                Layout.preferredHeight: 58
                Layout.alignment: Qt.AlignVCenter

                Canvas {
                    id: ringCanvas
                    anchors.fill: parent
                    antialiasing: true

                    property real pct: root.progress
                    onPctChanged: requestPaint()

                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();

                        var centerX = width / 2;
                        var centerY = height / 2;
                        var radius = (width / 2) - 4;
                        var lineWidth = 5;

                        // Track lingkaran latar (redup)
                        ctx.beginPath();
                        ctx.arc(centerX, centerY, radius, 0, 2 * Math.PI);
                        ctx.lineWidth = lineWidth;
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.18)";
                        ctx.stroke();

                        // Progress arc aktif (putih bersih)
                        var startAngle = -Math.PI / 2;
                        var endAngle = startAngle + (2 * Math.PI * pct);

                        ctx.beginPath();
                        ctx.arc(centerX, centerY, radius, startAngle, endAngle);
                        ctx.lineWidth = lineWidth;
                        ctx.lineCap = "round";
                        ctx.strokeStyle = "rgba(255, 255, 255, 0.92)";
                        ctx.stroke();
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: Math.round(root.progress * 100) + "%"
                    color: "#FFFFFF"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}

