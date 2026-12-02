import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // === UBAH BAGIAN INI ===
    property string eventName: "Target Rilis Proyek"
    property date targetDate: new Date("2026-12-31T23:59:59")
    // =======================

    property string timeRemaining: "Menghitung..."

    // Ukuran default widget di desktop
    Layout.minimumWidth: Kirigami.Units.gridUnit * 10
    Layout.minimumHeight: Kirigami.Units.gridUnit * 5

    function updateCountdown() {
        var now = new Date();
        var diff = targetDate - now;

        if (diff <= 0) {
            timeRemaining = "Waktu Habis!";
            return;
        }

        var days = Math.floor(diff / (1000 * 60 * 60 * 24));
        var hours = Math.floor((diff / (1000 * 60 * 60)) % 24);
        var minutes = Math.floor((diff / 1000 / 60) % 60);
        var seconds = Math.floor((diff / 1000) % 60);

        timeRemaining = days + "h " + hours + "j " + minutes + "m " + seconds + "d";
    }

    Timer {
        interval: 1000 // Update setiap 1 detik
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.updateCountdown()
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing

        PlasmaComponents.Label {
            text: root.eventName
            font.bold: true
            font.pointSize: 12
            Layout.alignment: Qt.AlignHCenter
        }

        PlasmaComponents.Label {
            text: root.timeRemaining
            font.pointSize: 18
            color: Kirigami.Theme.highlightColor
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
