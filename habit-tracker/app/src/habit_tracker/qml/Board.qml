import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic as C

Window {
    id: win
    readonly property color text: "#e8e8e8"
    readonly property color accent: "#3daee9"
    function faint(a) { return Qt.rgba(text.r, text.g, text.b, a); }
    property bool ready: false
    property string renaming: ""
    property string askDelete: ""

    flags: desktop.windowFlags
    title: tr.appName
    color: "#2a2d31"
    minimumWidth: 280
    minimumHeight: 160

    Component.onCompleted: {
        const g = board.geometry;
        const r = desktop.fit(g.x, g.y, g.width, g.height);
        x = r.x; y = r.y; width = r.width; height = r.height;
        ready = true;
        visible = true;
        desktop.pin(win);
    }
    function remember() { if (ready) board.setGeometry(x, y, width, height); }
    onXChanged: remember()
    onYChanged: remember()
    onWidthChanged: remember()
    onHeightChanged: remember()

    readonly property int count: board.columns.length
    readonly property real nameW: Math.min(150, width * 0.32)
    readonly property real extraW: board.editing ? 64 : 0
    readonly property real extraH: board.editing ? 44 : 0
    readonly property real cell: Math.max(16, Math.min(
        (width - nameW - extraW - 24) / Math.max(1, count),
        (height - header.height - extraH - 40) / (Math.max(1, board.habits.length) + 1)))

    Timer { id: deleteTimer; interval: 3000; onTriggered: win.askDelete = "" }

    // ---- header: drag to move ----
    Item {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
        height: 34
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.OpenHandCursor
            onPressed: win.startSystemMove()
        }
        Text {
            anchors { left: parent.left; verticalCenter: parent.verticalCenter; right: tools.left }
            text: board.title
            color: win.text
            font.bold: true
            font.pixelSize: 20
            elide: Text.ElideRight
        }
        Row {
            id: tools
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            IconButton { icon: "prev"; tip: tr.prevPeriod; visible: board.editing; onClicked: board.shift(-1) }
            IconButton { icon: "today"; tip: tr.thisWeek; visible: board.editing; onClicked: board.thisWeek() }
            IconButton { icon: "next"; tip: tr.nextPeriod; visible: board.editing; onClicked: board.shift(1) }
            IconButton { icon: "gear"; tip: tr.settings; visible: board.editing; onClicked: ui.showSettings() }
            IconButton {
                icon: board.editing ? "done" : "edit"
                tip: board.editing ? tr.doneEditing : tr.edit
                opacity: board.editing || hover.hovered ? 1 : 0.45
                onClicked: { board.editing = !board.editing; win.renaming = ""; }
            }
        }
    }
    HoverHandler { id: hover }

    Column {
        anchors { left: parent.left; top: header.bottom; leftMargin: 10; topMargin: 6 }
        visible: board.error === ""

        // ---- day headers ----
        Row {
            Item { width: win.nameW; height: win.cell }
            Repeater {
                model: board.columns
                Column {
                    required property var modelData
                    width: win.cell; height: win.cell
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: parent.modelData.weekday
                        font.pixelSize: Math.max(9, win.cell * 0.26)
                        color: parent.modelData.today ? win.accent : win.faint(0.7)
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: parent.modelData.day
                        font.pixelSize: Math.max(11, win.cell * 0.34)
                        font.bold: true
                        color: parent.modelData.today ? win.accent : win.text
                    }
                }
            }
            Row {
                visible: board.editing
                width: win.extraW; height: win.cell
                IconButton { icon: "minus"; tip: tr.removeDay; enabled: board.dayCount > 1
                             anchors.verticalCenter: parent.verticalCenter; onClicked: board.removeDay() }
                IconButton { icon: "plus"; tip: tr.addDay; enabled: board.dayCount < 31
                             anchors.verticalCenter: parent.verticalCenter; onClicked: board.addDay() }
            }
        }

        // ---- habit rows ----
        Repeater {
            model: board.habits
            Row {
                id: row
                required property var modelData
                Item {
                    width: win.nameW; height: win.cell
                    Text {
                        anchors.fill: parent
                        visible: win.renaming !== row.modelData.file
                        text: row.modelData.title
                        color: win.text
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        font.pixelSize: Math.max(12, win.cell * 0.36)
                        font.underline: board.editing && nameArea.containsMouse
                        MouseArea {
                            id: nameArea
                            anchors.fill: parent
                            enabled: board.editing
                            hoverEnabled: true
                            cursorShape: board.editing ? Qt.IBeamCursor : Qt.ArrowCursor
                            onClicked: win.renaming = row.modelData.file
                        }
                    }
                    C.TextField {
                        anchors.fill: parent
                        anchors.rightMargin: 4
                        visible: win.renaming === row.modelData.file
                        text: row.modelData.title
                        onVisibleChanged: if (visible) { forceActiveFocus(); selectAll(); }
                        onAccepted: { board.renameHabit(row.modelData.file, text); win.renaming = ""; }
                        Keys.onEscapePressed: win.renaming = ""
                    }
                }
                Repeater {
                    model: board.columns
                    Item {
                        id: cellItem
                        required property var modelData
                        required property int index
                        readonly property bool done: row.modelData.done[index] === true
                        width: win.cell; height: win.cell
                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: Math.max(2, win.cell * 0.1)
                            radius: width * 0.22
                            color: cellItem.done ? board.color : win.faint(cellArea.containsMouse ? 0.18 : 0.07)
                            border.width: cellItem.modelData.today ? 2 : 1
                            border.color: cellItem.modelData.today ? win.accent : win.faint(0.15)
                            Behavior on color { ColorAnimation { duration: 120 } }
                            Image {
                                anchors.centerIn: parent
                                width: parent.width * 0.6; height: width
                                sourceSize: Qt.size(48, 48)
                                source: iconDir + "check.svg"
                                visible: cellItem.done
                            }
                        }
                        MouseArea {
                            id: cellArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: board.toggle(row.modelData.file, cellItem.modelData.iso)
                        }
                    }
                }
                Item {
                    visible: board.editing
                    width: win.extraW; height: win.cell
                    IconButton {
                        anchors.centerIn: parent
                        visible: win.askDelete !== row.modelData.file
                        icon: "trash"; tip: tr.deleteHabit
                        onClicked: { win.askDelete = row.modelData.file; deleteTimer.restart(); }
                    }
                    C.Button {
                        anchors.centerIn: parent
                        visible: win.askDelete === row.modelData.file
                        text: tr.sure
                        palette.buttonText: "#e05555"
                        C.ToolTip.text: tr.confirmDel
                        C.ToolTip.visible: hovered
                        onClicked: { board.deleteHabit(row.modelData.file); win.askDelete = ""; }
                    }
                }
            }
        }

        // ---- new habit ----
        Row {
            visible: board.editing
            height: win.extraH
            spacing: 6
            C.TextField {
                id: newName
                width: Math.max(120, win.nameW + win.cell * win.count - 110)
                anchors.verticalCenter: parent.verticalCenter
                placeholderText: tr.newHabit
                onAccepted: { board.addHabit(text); text = ""; }
                Keys.onEscapePressed: text = ""
            }
            C.Button {
                anchors.verticalCenter: parent.verticalCenter
                text: tr.addRow
                enabled: newName.text.trim().length > 0
                onClicked: { board.addHabit(newName.text); newName.text = ""; }
            }
        }
    }

    // ---- no habits yet ----
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 20
        width: parent.width - 40
        spacing: 6
        visible: board.error === "" && board.habits.length === 0 && !board.editing
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: win.text
               font.pixelSize: 16; font.bold: true; text: tr.noHabits }
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: win.faint(0.7)
               wrapMode: Text.Wrap; text: tr.noHabitsHelp }
    }

    // ---- folder can't be read ----
    Column {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 6
        visible: board.error !== ""
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: win.text
               font.pixelSize: 16; font.bold: true; text: tr.cantRead }
        Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; color: win.faint(0.7)
               wrapMode: Text.Wrap; text: tr.cantReadHelp }
        C.Button { anchors.horizontalCenter: parent.horizontalCenter; text: tr.configure
                   onClicked: ui.showSettings() }
    }

    // ---- resize: edges and corner ----
    component Edge: MouseArea {
        property int edges
        onPressed: win.startSystemResize(edges)
    }
    Edge { edges: Qt.LeftEdge; cursorShape: Qt.SizeHorCursor
           anchors { left: parent.left; top: parent.top; bottom: parent.bottom } width: 6 }
    Edge { edges: Qt.RightEdge; cursorShape: Qt.SizeHorCursor
           anchors { right: parent.right; top: parent.top; bottom: parent.bottom } width: 6 }
    Edge { edges: Qt.BottomEdge; cursorShape: Qt.SizeVerCursor
           anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 6 }
    Edge { edges: Qt.TopEdge; cursorShape: Qt.SizeVerCursor
           anchors { left: parent.left; right: parent.right; top: parent.top } height: 4 }
    Item {
        width: 22; height: 22
        anchors { right: parent.right; bottom: parent.bottom }
        Canvas {
            anchors.fill: parent
            opacity: hover.hovered ? 0.6 : 0.25
            onPaint: {
                const c = getContext("2d");
                c.strokeStyle = "#e8e8e8"; c.lineWidth = 1.5;
                for (let i = 1; i <= 3; i++) {
                    c.beginPath(); c.moveTo(width - 4 * i - 3, height - 3); c.lineTo(width - 3, height - 4 * i - 3); c.stroke();
                }
            }
        }
        Edge { anchors.fill: parent; anchors.margins: -2
               edges: Qt.RightEdge | Qt.BottomEdge; cursorShape: Qt.SizeFDiagCursor }
    }
}
