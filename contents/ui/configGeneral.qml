import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property string cfg_widgetMode: "countdown"
    property alias cfg_eventName: eventNameField.text
    property string cfg_startDate: ""
    property string cfg_targetDate: "2026-12-31"

    function getTodayStr() {
        var now = new Date();
        var y = now.getFullYear();
        var m = ("0" + (now.getMonth() + 1)).slice(-2);
        var d = ("0" + now.getDate()).slice(-2);
        return y + "-" + m + "-" + d;
    }

    // Jika widget baru pertama kali dipasang dan startDate belum terisi, isi otomatis hari ini
    Component.onCompleted: {
        if (!cfg_startDate || cfg_startDate === "") {
            cfg_startDate = getTodayStr();
        }
    }

    // Pemilih Mode Widget (Countdown atau Todolist)
    ComboBox {
        id: modeCombo
        Kirigami.FormData.label: "Tipe Widget:"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Countdown Event", value: "countdown" },
            { text: "Todolist", value: "todo" }
        ]
        currentIndex: page.cfg_widgetMode === "todo" ? 1 : 0
        onActivated: page.cfg_widgetMode = currentValue
    }

    // Input Nama Event (Hanya tampil jika mode Countdown)
    TextField {
        id: eventNameField
        Kirigami.FormData.label: "Nama Event:"
        placeholderText: "Misal: Ujian Akhir / Rilis Produk"
        visible: page.cfg_widgetMode === "countdown"
    }

    // Komponen Date Picker Pop-up
    component DatePickerButton: Button {
        id: pickerBtn
        property string selectedDateStr: "2026-12-31"
        signal datePicked(string newDateStr)

        function parseDate(str) {
            var parts = str.split("-");
            if (parts.length === 3) {
                return new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]));
            }
            return new Date();
        }

        function formatDate(dt) {
            var y = dt.getFullYear();
            var m = ("0" + (dt.getMonth() + 1)).slice(-2);
            var d = ("0" + dt.getDate()).slice(-2);
            return y + "-" + m + "-" + d;
        }

        function formatDisplay(str) {
            var dt = parseDate(str);
            return Qt.formatDate(dt, "dd MMMM yyyy");
        }

        text: formatDisplay(selectedDateStr)
        icon.name: "view-calendar"

        onClicked: {
            var dt = parseDate(selectedDateStr);
            calGrid.year = dt.getFullYear();
            calGrid.month = dt.getMonth();
            calPopup.open();
        }

        Popup {
            id: calPopup
            y: pickerBtn.height + 4
            width: 280
            padding: 12
            modal: true
            focus: true
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

            ColumnLayout {
                anchors.fill: parent
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true

                    ToolButton {
                        icon.name: "go-previous"
                        onClicked: {
                            if (calGrid.month === 0) {
                                calGrid.month = 11;
                                calGrid.year -= 1;
                            } else {
                                calGrid.month -= 1;
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        font.bold: true
                        text: Qt.formatDate(new Date(calGrid.year, calGrid.month, 1), "MMMM yyyy")
                    }

                    ToolButton {
                        icon.name: "go-next"
                        onClicked: {
                            if (calGrid.month === 11) {
                                calGrid.month = 0;
                                calGrid.year += 1;
                            } else {
                                calGrid.month += 1;
                            }
                        }
                    }
                }

                DayOfWeekRow {
                    locale: calGrid.locale
                    Layout.fillWidth: true
                }

                MonthGrid {
                    id: calGrid
                    Layout.fillWidth: true
                    locale: Qt.locale("id_ID")

                    delegate: Button {
                        flat: true
                        highlighted: model.date.toDateString() === pickerBtn.parseDate(pickerBtn.selectedDateStr).toDateString()
                        opacity: model.month === calGrid.month ? 1.0 : 0.35
                        text: model.day
                        padding: 4

                        onClicked: {
                            var formatted = pickerBtn.formatDate(model.date);
                            pickerBtn.selectedDateStr = formatted;
                            pickerBtn.datePicked(formatted);
                            calPopup.close();
                        }
                    }
                }
            }
        }
    }

    // Hanya ada satu pemilih tanggal: Tanggal Target (Hari H) (Hanya tampil jika mode Countdown)
    DatePickerButton {
        id: targetPicker
        Kirigami.FormData.label: "Tanggal Target (Hari H):"
        visible: page.cfg_widgetMode === "countdown"
        selectedDateStr: page.cfg_targetDate
        onDatePicked: (newDateStr) => {
            if (newDateStr !== page.cfg_targetDate) {
                page.cfg_targetDate = newDateStr;
                // Otomatis set tanggal mulai ke hari ini saat target baru dipilih
                page.cfg_startDate = page.getTodayStr();
            }
        }
    }
}

