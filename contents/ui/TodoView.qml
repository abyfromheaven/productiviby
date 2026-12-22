import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtCore

Item {
    id: root

    // Muat font Indie Flower langsung dari folder widget
    FontLoader {
        id: handwritingFont
        source: "../fonts/IndieFlower-Regular.ttf"
    }

    Settings {
        id: storage
        category: "ProductivibyTodo"
        property string savedTasks: "[]"
    }

    ListModel {
        id: todoModel
    }

    function saveTasks() {
        var arr = [];
        for (var i = 0; i < todoModel.count; i++) {
            arr.push({
                text: todoModel.get(i).text,
                done: todoModel.get(i).done
            });
        }
        storage.savedTasks = JSON.stringify(arr);
    }

    function loadTasks() {
        todoModel.clear();
        try {
            var arr = JSON.parse(storage.savedTasks);
            for (var i = 0; i < arr.length; i++) {
                todoModel.append(arr[i]);
            }
        } catch (e) {}
    }

    function addTask() {
        var cleanText = taskInput.text.trim();
        if (cleanText !== "") {
            todoModel.append({ text: cleanText, done: false });
            taskInput.text = "";
            saveTasks();
        }
    }

    Component.onCompleted: loadTasks()

    Item {
        id: paperSheet
        anchors.fill: parent
        anchors.margins: 18
        rotation: -2.2
        antialiasing: true

        // 1. Bentuk Kertas + Sobekan Bergerigi di Sisi Kanan
        Shape {
            id: paperShape
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "#F4F3EF"
                strokeColor: "#1A000000"
                strokeWidth: 1

                startX: 0; startY: 0
                PathLine { x: paperShape.width - 8; y: 0 }
                PathLine { x: paperShape.width - 3; y: paperShape.height * 0.08 }
                PathLine { x: paperShape.width - 9; y: paperShape.height * 0.16 }
                PathLine { x: paperShape.width - 2; y: paperShape.height * 0.25 }
                PathLine { x: paperShape.width - 7; y: paperShape.height * 0.34 }
                PathLine { x: paperShape.width - 1; y: paperShape.height * 0.43 }
                PathLine { x: paperShape.width - 8; y: paperShape.height * 0.52 }
                PathLine { x: paperShape.width - 3; y: paperShape.height * 0.61 }
                PathLine { x: paperShape.width - 9; y: paperShape.height * 0.70 }
                PathLine { x: paperShape.width - 2; y: paperShape.height * 0.79 }
                PathLine { x: paperShape.width - 6; y: paperShape.height * 0.89 }
                PathLine { x: paperShape.width - 1; y: paperShape.height }
                PathLine { x: 0; y: paperShape.height }
                PathLine { x: 0; y: 0 }
            }
        }

        // 2. Lubang Binder di Sisi Kiri Kertas
        Column {
            id: binderHoles
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: 22
            anchors.bottomMargin: 22
            spacing: Math.max(14, (height - 14 * 7) / 6)

            Repeater {
                model: 7
                Rectangle {
                    width: 14
                    height: 14
                    radius: 7
                    color: "#3A3A3C"
                    border.color: "#22000000"
                    border.width: 1
                }
            }
        }

        // 3. Garis-Garis Buku Tulis Horizontal (Diturunkan agar dimulai di bawah input)
        Column {
            anchors.left: binderHoles.right
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 12
            anchors.rightMargin: 16
            anchors.topMargin: 72
            spacing: 26

            Repeater {
                model: Math.floor((parent.height) / 27)
                Rectangle {
                    width: parent.width
                    height: 1
                    color: "#266B7A8C"
                }
            }
        }

        // 4. Konten Todolist
        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 38
            anchors.rightMargin: 18
            anchors.topMargin: 12
            anchors.bottomMargin: 18
            spacing: 6

            // Judul di tengah bagian atas kertas
            Text {
                text: "My Todolist"
                color: "#1F1F1F"
                font.family: handwritingFont.name
                font.pixelSize: 19
                font.bold: true
                Layout.alignment: Qt.AlignHCenter
            }

            // Input Tugas Baru
            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                TextInput {
                    id: taskInput
                    Layout.fillWidth: true
                    color: "#262626"
                    font.family: handwritingFont.name
                    font.pixelSize: 15
                    clip: true
                    verticalAlignment: TextInput.AlignVCenter
                    onAccepted: root.addTask()

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: taskInput.forceActiveFocus()
                    }

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        text: "Tulis catatan..."
                        color: "#8C8C8C"
                        font.family: handwritingFont.name
                        font.pixelSize: 15
                        visible: !taskInput.text && !taskInput.activeFocus
                    }
                }

                Rectangle {
                    width: 22
                    height: 22
                    radius: 6
                    color: addMouse.containsMouse ? "#26000000" : "#12000000"

                    Text {
                        anchors.centerIn: parent
                        text: "+"
                        color: "#262626"
                        font.pixelSize: 15
                        font.bold: true
                    }

                    MouseArea {
                        id: addMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.addTask()
                    }
                }
            }

            // Daftar Tugas
            ListView {
                id: todoListView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: todoModel
                spacing: 6

                delegate: RowLayout {
                    width: todoListView.width
                    height: 24
                    spacing: 8

                    Rectangle {
                        width: 15
                        height: 15
                        radius: 4
                        color: model.done ? "#333333" : "transparent"
                        border.color: "#4D4D4D"
                        border.width: 1.5

                        Text {
                            anchors.centerIn: parent
                            text: "✓"
                            color: "#F4F3EF"
                            font.pixelSize: 10
                            font.bold: true
                            visible: model.done
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                todoModel.setProperty(index, "done", !model.done);
                                root.saveTasks();
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: model.text
                        color: model.done ? "#8C8C8C" : "#222222"
                        font.family: handwritingFont.name
                        font.pixelSize: 15
                        font.strikeout: model.done
                        elide: Text.ElideRight

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                todoModel.setProperty(index, "done", !model.done);
                                root.saveTasks();
                            }
                        }
                    }

                    Text {
                        text: "×"
                        color: delMouse.containsMouse ? "#C93B3B" : "#999999"
                        font.pixelSize: 15
                        font.bold: true

                        MouseArea {
                            id: delMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                todoModel.remove(index);
                                root.saveTasks();
                            }
                        }
                    }
                }
            }
        }

        // 5. Selotip Pojok Kiri Atas
        Rectangle {
            width: 68
            height: 20
            x: -14
            y: -6
            rotation: -24
            color: "#A67C582B"
            border.color: "#22FFFFFF"
            border.width: 0.5
        }

        // 6. Selotip Pojok Kanan Bawah
        Rectangle {
width: 68
height: 20
anchors.right: parent.right
anchors.bottom: parent.bottom
anchors.rightMargin: -14
anchors.bottomMargin: -4
rotation: -24
color: "#A67C582B"
border.color: "#22FFFFFF"
border.width: 0.5
}
}
}
