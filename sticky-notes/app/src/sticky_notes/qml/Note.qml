import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic as C

Window {
    id: win
    required property QtObject note

    // same palette as the Plasma widget
    readonly property var colors: ({
        yellow: { bg: "#fff3a8", bar: "#f7e06e" },
        pink:   { bg: "#ffd1dc", bar: "#f8aabd" },
        green:  { bg: "#d4f5c9", bar: "#ade59a" },
        blue:   { bg: "#cde8ff", bar: "#9fcff7" },
        purple: { bg: "#e6d6ff", bar: "#cbb0fa" },
        orange: { bg: "#ffe0bf", bar: "#fbc48c" },
        white:  { bg: "#fafafa", bar: "#e3e3e3" }
    })
    readonly property var col: colors[note.color] || colors.yellow
    readonly property alias editorText: editor.text
    property bool ready: false
    property bool askDelete: false
    property bool paletteOpen: false

    flags: desktop.windowFlags
    title: tr.appName
    color: col.bg
    minimumWidth: 160
    minimumHeight: 120

    Component.onCompleted: {
        const g = note.geometry;
        const r = desktop.fit(g.x, g.y, g.width, g.height);
        x = r.x; y = r.y; width = r.width; height = r.height;
        ready = true;
        visible = true;
        desktop.pin(win);
    }
    function remember() { if (ready) note.setGeometry(x, y, width, height); }
    onXChanged: remember()
    onYChanged: remember()
    onWidthChanged: remember()
    onHeightChanged: remember()

    HoverHandler { id: hover }

    // ---- top bar: drag to move ----
    Rectangle {
        id: bar
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: 30
        color: win.col.bar

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.OpenHandCursor
            onPressed: win.startSystemMove()
        }

        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 2 }
            opacity: hover.hovered || win.paletteOpen || win.askDelete ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }

            Repeater {
                model: win.paletteOpen ? Object.keys(win.colors) : []
                Rectangle {
                    required property string modelData
                    width: 18; height: 18; radius: 9
                    anchors.verticalCenter: parent.verticalCenter
                    color: win.colors[modelData].bar
                    border.width: win.note.color === modelData ? 2 : 1
                    border.color: "#55000000"
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { win.note.color = parent.modelData; win.paletteOpen = false; }
                    }
                }
            }
            Item { width: 4; height: 1; visible: win.paletteOpen }

            IconButton { icon: "palette"; tip: tr.color; onClicked: win.paletteOpen = !win.paletteOpen }
            IconButton { icon: "copy"; tip: tr.duplicate; visible: !win.paletteOpen; onClicked: notes.duplicate(win.note) }
            IconButton { icon: "plus"; tip: tr.newNote; visible: !win.paletteOpen; onClicked: notes.newNote(win.x + 30, win.y + 30) }
            IconButton { icon: "gear"; tip: tr.settings; visible: !win.paletteOpen; onClicked: ui.showSettings() }
            IconButton {
                icon: win.askDelete ? "check" : "trash"
                tip: win.askDelete ? tr.confirmDel : tr.del
                danger: win.askDelete
                visible: !win.paletteOpen
                onClicked: {
                    if (win.askDelete) notes.remove(win.note);
                    else { win.askDelete = true; deleteTimer.restart(); }
                }
            }
        }
        Timer { id: deleteTimer; interval: 3000; onTriggered: win.askDelete = false }
    }

    // ---- text ----
    C.ScrollView {
        anchors { left: parent.left; right: parent.right; top: bar.bottom; bottom: errorBar.top }
        anchors.margins: 6
        anchors.bottomMargin: 14

        C.TextArea {
            id: editor
            Component.onCompleted: text = win.note.text
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            color: "#2b2b2b"
            selectedTextColor: "#ffffff"
            selectionColor: "#5a7fd1"
            placeholderText: tr.placeholder
            placeholderTextColor: "#80000000"
            font.pixelSize: win.note.fontSize
            background: null
            onTextChanged: if (text !== win.note.text) win.note.text = text
            Connections {   // change that came from the file (e.g. Obsidian)
                target: win.note
                function onExternalText(t) {
                    if (editor.text === t) return;
                    const c = editor.cursorPosition;
                    editor.text = t;
                    editor.cursorPosition = Math.min(c, editor.length);
                }
            }
            Keys.onPressed: (e) => {
                if (e.modifiers & Qt.ControlModifier) {
                    if (e.key === Qt.Key_Plus || e.key === Qt.Key_Equal) { win.note.fontSize += 1; e.accepted = true; }
                    else if (e.key === Qt.Key_Minus) { win.note.fontSize -= 1; e.accepted = true; }
                }
            }
            WheelHandler {
                acceptedModifiers: Qt.ControlModifier
                onWheel: (e) => win.note.fontSize += (e.angleDelta.y > 0 ? 1 : -1)
            }
        }
    }

    // ---- folder error ----
    Rectangle {
        id: errorBar
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: win.note.error !== "" ? errorText.implicitHeight + 8 : 0
        visible: height > 0
        color: "#e05555"
        Text {
            id: errorText
            anchors { fill: parent; margins: 4; rightMargin: 24 }
            text: tr.folderError + " " + win.note.error
            color: "white"
            font.pixelSize: 11
            elide: Text.ElideRight
            maximumLineCount: 2
            wrapMode: Text.Wrap
        }
    }

    // ---- resize: edges and corner grip ----
    component Edge: MouseArea {
        property int edges
        onPressed: win.startSystemResize(edges)
    }
    Edge { edges: Qt.LeftEdge; cursorShape: Qt.SizeHorCursor
           anchors { left: parent.left; top: bar.bottom; bottom: parent.bottom } width: 6 }
    Edge { edges: Qt.RightEdge; cursorShape: Qt.SizeHorCursor
           anchors { right: parent.right; top: bar.bottom; bottom: parent.bottom } width: 6 }
    Edge { edges: Qt.BottomEdge; cursorShape: Qt.SizeVerCursor
           anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 6 }
    Edge { edges: Qt.TopEdge; cursorShape: Qt.SizeVerCursor
           anchors { left: parent.left; right: parent.right; top: parent.top } height: 4 }
    Edge { edges: Qt.LeftEdge | Qt.BottomEdge; cursorShape: Qt.SizeBDiagCursor
           anchors { left: parent.left; bottom: parent.bottom } width: 12; height: 12 }
    Item {
        width: 22; height: 22
        anchors { right: parent.right; bottom: parent.bottom }
        Canvas {
            anchors.fill: parent
            opacity: hover.hovered ? 0.55 : 0.2
            onPaint: {
                const c = getContext("2d");
                c.strokeStyle = "#000"; c.lineWidth = 1.5;
                for (let i = 1; i <= 3; i++) {
                    c.beginPath(); c.moveTo(width - 4 * i - 3, height - 3); c.lineTo(width - 3, height - 4 * i - 3); c.stroke();
                }
            }
        }
        Edge {
            anchors.fill: parent
            anchors.margins: -2
            edges: Qt.RightEdge | Qt.BottomEdge
            cursorShape: Qt.SizeFDiagCursor
        }
    }
}
