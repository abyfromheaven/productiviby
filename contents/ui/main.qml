import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property string currentMode: Plasmoid.configuration.widgetMode || "countdown"

    Layout.minimumWidth: currentMode === "todo" ? 260 : 180
    Layout.minimumHeight: currentMode === "todo" ? 280 : 180
    implicitWidth: currentMode === "todo" ? 290 : 190
    implicitHeight: currentMode === "todo" ? 330 : 190

    Loader {
        anchors.fill: parent
        source: root.currentMode === "todo" ? "TodoView.qml" : "CountdownView.qml"
    }
}

