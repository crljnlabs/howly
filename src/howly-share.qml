// howly-share.qml — the share window. Data comes from howly-share (Python):
// context properties payload*, isDark, and the `backend` object's signals.
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Effects

Window {
    id: win
    readonly property int pad: 22                 // room for the shadow
    width: 452 + 2 * pad
    height: card.implicitHeight + 2 * pad
    visible: true
    color: "transparent"
    flags: Qt.Dialog | Qt.FramelessWindowHint
    title: "howly"

    // --- palette (follows the desktop's light/dark scheme) --------------------
    readonly property color cBg:      isDark ? "#25252B" : "#FBFBFD"
    readonly property color cLine:    isDark ? "#383842" : "#E4E3EC"
    readonly property color cText:    isDark ? "#F2F2F7" : "#17163A"
    readonly property color cMuted:   isDark ? "#A3A2B3" : "#5E5D75"
    readonly property color cAvatar:  isDark ? "#34343F" : "#ECEBF6"
    readonly property color cHover:   isDark ? "#2E2E37" : "#F1F0F7"
    readonly property color cAccent:  isDark ? "#9B99F5" : "#4C4AA8"
    readonly property color cOk:      isDark ? "#4CC98A" : "#1E8E55"
    readonly property color cBad:     isDark ? "#F07A7E" : "#C9343A"
    readonly property color cWarn:    isDark ? "#F5C463" : "#8A5A00"

    property bool searching: false
    property bool busy: false                     // a transfer is running
    property bool wasActive: false
    property bool closing: false
    property string notice: ""                    // hint line under the devices

    function closeSoon(ms) { closeTimer.interval = ms; closeTimer.restart() }
    function closeNow() {
        if (closing) return
        closing = true
        backend.cancel()
        outro.start()
    }
    Timer { id: closeTimer; onTriggered: win.closeNow() }

    // Clicking elsewhere closes it, but never in the middle of a transfer.
    onActiveChanged: {
        if (active) wasActive = true
        else if (wasActive && !busy) closeNow()
    }
    Component.onCompleted: requestActivate()

    ListModel { id: devices }   // name, kind, seen, phase, progress, detail

    function indexOf(name) {
        for (let i = 0; i < devices.count; i++)
            if (devices.get(i).name === name) return i
        return -1
    }

    Connections {
        target: backend
        function onDeviceFound(name, kind, seen) {
            const i = indexOf(name)
            if (i < 0) {
                // seen devices go before the ones that only come from memory
                let at = devices.count
                if (seen) { at = 0; while (at < devices.count && devices.get(at).seen) at++ }
                devices.insert(at, { name: name, kind: kind, seen: seen, phase: "idle", progress: 0, detail: "" })
            } else if (seen && !devices.get(i).seen) {
                devices.setProperty(i, "seen", true)
                let to = 0; while (to < i && devices.get(to).seen) to++
                if (to !== i) devices.move(i, to, 1)
            }
        }
        function onSearchingChanged(on) { win.searching = on }
        function onSendUpdate(name, state, progress, detail) {
            let i = indexOf(name)
            if (i < 0) return
            devices.setProperty(i, "phase", state)
            devices.setProperty(i, "progress", progress)
            devices.setProperty(i, "detail", detail)
            win.busy = (state === "looking" || state === "asking" || state === "sending")
            if (state === "looking") lookingHint.restart()
            else lookingHint.stop()
            if (state === "done") { win.notice = ""; win.closeSoon(1400) }
            if (state === "declined") win.notice = name + " declined."
            if (state === "failed") win.notice = name + " didn't answer. On the iPhone: Control Center → AirDrop → Everyone for 10 Minutes."
        }
    }
    Timer {   // still "looking" after a while: most likely Contacts Only on the iPhone
        id: lookingHint; interval: 6000
        onTriggered: win.notice = "Not answering yet. On the iPhone: Control Center → AirDrop → Everyone for 10 Minutes."
    }

    Shortcut { sequence: "Escape"; onActivated: win.closeNow() }

    // --- card -----------------------------------------------------------------
    Item {
        id: frame
        anchors.fill: parent
        anchors.margins: win.pad
        opacity: 0
        scale: 0.97
        Component.onCompleted: intro.start()
        ParallelAnimation {
            id: intro
            NumberAnimation { target: frame; property: "opacity"; to: 1; duration: 160; easing.type: Easing.OutCubic }
            NumberAnimation { target: frame; property: "scale"; to: 1; duration: 200; easing.type: Easing.OutCubic }
        }
        ParallelAnimation {
            id: outro
            NumberAnimation { target: frame; property: "opacity"; to: 0; duration: 120 }
            NumberAnimation { target: frame; property: "scale"; to: 0.97; duration: 120 }
            onFinished: Qt.quit()
        }

        RectangularShadow {
            anchors.fill: card
            radius: card.radius
            blur: 28
            offset.y: 8
            color: isDark ? Qt.rgba(0, 0, 0, 0.55) : Qt.rgba(0.09, 0.08, 0.23, 0.18)
        }

        Rectangle {
            id: card
            width: parent.width
            implicitHeight: content.implicitHeight + 36
            radius: 20
            color: win.cBg
            border.color: win.cLine
            border.width: 1

            ColumnLayout {
                id: content
                x: 20; y: 18
                width: parent.width - 40
                spacing: 14

                // header: what is being shared
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14
                    Item {
                        Layout.preferredWidth: 52; Layout.preferredHeight: 52
                        Rectangle { anchors.fill: parent; radius: 12; color: win.cAvatar; visible: payloadThumb === "" }
                        Image {
                            visible: payloadThumb === ""
                            anchors.centerIn: parent
                            width: 36; height: 36
                            sourceSize: Qt.size(72, 72)
                            source: payloadThumb === "" ? "image://icon/" + payloadIcon : ""
                        }
                        Image {
                            anchors.fill: parent
                            visible: payloadThumb !== ""
                            source: payloadThumb !== "" ? "image://thumb/payload" : ""
                            sourceSize: Qt.size(156, 156)
                            asynchronous: true
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            Layout.fillWidth: true
                            text: payloadTitle
                            color: win.cText
                            font.pixelSize: 15; font.weight: Font.DemiBold
                            elide: Text.ElideMiddle
                        }
                        Text {
                            Layout.fillWidth: true
                            text: payloadSubtitle
                            color: win.cMuted
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                    // close button
                    Rectangle {
                        id: closeBtn
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        Layout.alignment: Qt.AlignTop
                        radius: 14
                        color: closeArea.containsMouse ? win.cHover : "transparent"
                        Accessible.role: Accessible.Button
                        Accessible.name: "Close"
                        Rectangle { anchors.centerIn: parent; width: 13; height: 1.8; radius: 1; rotation: 45; color: win.cMuted }
                        Rectangle { anchors.centerIn: parent; width: 13; height: 1.8; radius: 1; rotation: -45; color: win.cMuted }
                        MouseArea { id: closeArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.closeNow() }
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: win.cLine }

                // section title + search state
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        text: "Nearby"
                        color: win.cMuted
                        font.pixelSize: 12; font.weight: Font.DemiBold
                        font.letterSpacing: 0.4
                    }
                    Row {   // three breathing dots while searching
                        visible: win.searching
                        spacing: 4
                        Repeater {
                            model: 3
                            Rectangle {
                                width: 5; height: 5; radius: 2.5; color: win.cAccent
                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    PauseAnimation { duration: index * 160 }
                                    NumberAnimation { from: 0.25; to: 1; duration: 420 }
                                    NumberAnimation { from: 1; to: 0.25; duration: 420 }
                                    PauseAnimation { duration: (2 - index) * 160 }
                                }
                            }
                        }
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        visible: !win.searching && !win.busy
                        text: "Search again"
                        color: win.cAccent
                        font.pixelSize: 12; font.weight: Font.DemiBold
                        MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: backend.search() }
                    }
                }

                // devices
                Flow {
                    id: grid
                    Layout.fillWidth: true
                    spacing: 6
                    visible: devices.count > 0
                    Repeater {
                        model: devices
                        delegate: Item {
                id: tile
                required property int index
                required property string name
                required property string kind
                required property bool seen
                required property string phase
                required property real progress
                required property string detail
                readonly property bool active: phase !== "idle"
                readonly property bool working: phase === "looking" || phase === "asking" || phase === "sending"
                width: 100
                height: 124
                opacity: (win.busy && !active) ? 0.35 : (seen || active ? 1 : 0.5)
                Behavior on opacity { NumberAnimation { duration: 150 } }

                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: area.containsMouse && !win.busy ? win.cHover : "transparent"
                }

                Item {
                    id: avatarBox
                    width: 72; height: 72
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 8
                    scale: area.pressed ? 0.95 : (area.containsMouse && !win.busy ? 1.04 : 1)
                    Behavior on scale { NumberAnimation { duration: 120 } }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 62; height: 62; radius: 31
                        color: tile.phase === "done" ? win.cOk : win.cAvatar
                        Behavior on color { ColorAnimation { duration: 200 } }
                    }
                    DeviceGlyph {
                        anchors.centerIn: parent
                        kind: tile.kind
                        ink: win.cText
                        visible: tile.phase !== "done"
                    }
                    // check mark when sent
                    Shape {
                        anchors.centerIn: parent
                        width: 26; height: 20
                        visible: tile.phase === "done"
                        ShapePath {
                            strokeColor: "white"; strokeWidth: 3.2; fillColor: "transparent"
                            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
                            startX: 2; startY: 10
                            PathLine { x: 9.5; y: 17.5 }
                            PathLine { x: 24; y: 2.5 }
                        }
                    }
                    // track + progress ring
                    Shape {
                        anchors.fill: parent
                        visible: tile.working
                        ShapePath {
                            strokeColor: Qt.rgba(win.cAccent.r, win.cAccent.g, win.cAccent.b, 0.2)
                            strokeWidth: 3; fillColor: "transparent"
                            PathAngleArc { centerX: 36; centerY: 36; radiusX: 34; radiusY: 34; startAngle: 0; sweepAngle: 360 }
                        }
                    }
                    Shape {   // determinate while bytes flow
                        anchors.fill: parent
                        visible: tile.phase === "sending"
                        ShapePath {
                            strokeColor: win.cAccent; strokeWidth: 3; fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            PathAngleArc {
                                centerX: 36; centerY: 36; radiusX: 34; radiusY: 34
                                startAngle: -90; sweepAngle: Math.max(2, 360 * tile.progress)
                            }
                        }
                    }
                    Shape {   // indeterminate while looking / waiting for accept
                        id: spinner
                        anchors.fill: parent
                        visible: tile.phase === "looking" || tile.phase === "asking"
                        ShapePath {
                            strokeColor: win.cAccent; strokeWidth: 3; fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            PathAngleArc { centerX: 36; centerY: 36; radiusX: 34; radiusY: 34; startAngle: -90; sweepAngle: 80 }
                        }
                        RotationAnimator on rotation {
                            running: spinner.visible
                            from: 0; to: 360; duration: 1100; loops: Animation.Infinite
                        }
                    }
                }

                Text {
                    id: label
                    anchors.top: avatarBox.bottom
                    anchors.topMargin: 4
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 8
                    horizontalAlignment: Text.AlignHCenter
                    text: tile.name
                    color: win.cText
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    lineHeight: 0.95
                }
                Text {
                    anchors.top: label.bottom
                    anchors.topMargin: 1
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 4
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    font.pixelSize: 11
                    text: {
                        switch (tile.phase) {
                        case "looking":  return "Connecting …"
                        case "asking":   return "Waiting …"
                        case "sending":  return Math.round(tile.progress * 100) + " %"
                        case "done":     return "Sent"
                        case "declined": return "Declined"
                        case "failed":   return "Not reached"
                        default:         return tile.seen ? "" : "Not nearby"
                        }
                    }
                    color: tile.phase === "done" ? win.cOk
                         : (tile.phase === "declined" || tile.phase === "failed") ? win.cBad
                         : win.cMuted
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !win.busy
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        win.notice = ""
                        if (!tile.seen)
                            win.notice = tile.name + " hasn't answered yet — trying anyway."
                        backend.send(tile.name)
                    }
                }
                Accessible.role: Accessible.Button
                Accessible.name: "Send to " + tile.name
            }
                    }
                }

                // empty state
                Item {
                    visible: devices.count === 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 118
                    Column {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: win.searching ? "Looking for nearby devices …" : "No devices found"
                            color: win.cText
                            font.pixelSize: 14
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: content.width - 40
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            text: "Unlock the iPhone and set Control Center → AirDrop → Everyone for 10 Minutes."
                            color: win.cMuted
                            font.pixelSize: 12
                        }
                    }
                }

                Text {
                    visible: win.notice !== ""
                    Layout.fillWidth: true
                    text: win.notice
                    wrapMode: Text.WordWrap
                    color: win.cWarn
                    font.pixelSize: 12
                }
            }
        }
    }

    // simple line drawings, so every device looks the same weight
    component DeviceGlyph: Item {
        property string kind: "other"
        property color ink: "black"
        width: 34; height: 34
        Rectangle {   // phone
            visible: kind === "phone"
            anchors.centerIn: parent
            width: 17; height: 28; radius: 4.5
            color: "transparent"; border.width: 2.2; border.color: ink
            Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 3.2; width: 5; height: 2; radius: 1; color: ink }
        }
        Rectangle {   // tablet
            visible: kind === "tablet"
            anchors.centerIn: parent
            width: 24; height: 30; radius: 4
            color: "transparent"; border.width: 2.2; border.color: ink
        }
        Item {        // laptop
            visible: kind === "laptop"
            anchors.centerIn: parent
            width: 32; height: 23
            Rectangle { x: 3; y: 0; width: 26; height: 18; radius: 2.5; color: "transparent"; border.width: 2.2; border.color: ink }
            Rectangle { x: 0; y: 19.5; width: 32; height: 3; radius: 1.5; color: ink }
        }
        Item {        // desktop
            visible: kind === "desktop"
            anchors.centerIn: parent
            width: 30; height: 27
            Rectangle { x: 0; y: 0; width: 30; height: 20; radius: 2.5; color: "transparent"; border.width: 2.2; border.color: ink }
            Rectangle { x: 13; y: 20; width: 4; height: 5; color: ink }
            Rectangle { x: 8; y: 24.5; width: 14; height: 2.5; radius: 1.2; color: ink }
        }
        Rectangle {   // anything else
            visible: kind === "other"
            anchors.centerIn: parent
            width: 22; height: 22; radius: 11
            color: "transparent"; border.width: 2.2; border.color: ink
        }
    }
}
