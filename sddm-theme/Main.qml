// SDDM login screen. Same palette as ~/.config/waybar/style.css.
// Preview without logging out: see "Login screen" in AGENTS.md.
import QtQuick

Rectangle {
    id: root
    color: glass

    readonly property color glass: "#16161f"
    readonly property color raised: "#242233"
    readonly property color text: "#dcd9ec"
    readonly property color muted: "#8f8bab"
    readonly property color lavender: "#b9a5ec"
    readonly property color slate: "#8fa3dc"
    readonly property color rose: "#e88ba0"
    readonly property color ink: "#14131c"
    // ROYGBIV, Sunday to Saturday, as in the bar
    readonly property var dayColors: ["#f2777a", "#f5a05f", "#f0d264", "#86cf8a", "#6cb0f2", "#8288f0", "#c78af0"]

    // Sizes below are for a 1440p screen; taller ones (the 4K) scale up
    readonly property real zoom: Math.max(1, height / 1440)

    property date now: new Date()
    property int session: Math.max(0, sessionModel.lastIndex)
    property string status: ""
    property bool failed: false

    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }

    function login() {
        failed = false
        status = "Signing in…"
        sddm.login(user.text, password.text, session)
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true
            root.status = "That didn't work. Try again."
            password.text = ""
            password.forceActiveFocus()
            shake.restart()
        }
        function onInformationMessage(message) { root.status = message }
    }

    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    // ---------- Clock ----------
    Column {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.2
        scale: root.zoom
        transformOrigin: Item.Top
        spacing: 6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm")
            color: root.text
            font { family: "Inter"; pixelSize: 128; weight: Font.DemiBold; features: { "tnum": 1 } }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            Text {
                text: root.now.toLocaleDateString(Qt.locale("en_US"), "dddd")
                color: root.dayColors[root.now.getDay()]
                font { family: "Inter"; pixelSize: 26; weight: Font.DemiBold }
            }
            Text {
                text: root.now.toLocaleDateString(Qt.locale("en_US"), "dd MMMM yyyy")
                color: root.alpha(root.text, 0.75)
                font { family: "Inter"; pixelSize: 26 }
            }
        }
    }

    // ---------- Login card (main monitor only) ----------
    Rectangle {
        id: card
        visible: primaryScreen
        width: 400
        height: form.height + 56
        radius: 24
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: 0
        y: parent.height * 0.48
        scale: root.zoom
        transformOrigin: Item.Top
        border { width: 1; color: root.alpha(root.lavender, 0.2) }
        gradient: Gradient {
            GradientStop { position: 0; color: root.alpha(root.raised, 0.88) }
            GradientStop { position: 1; color: root.alpha(root.glass, 0.88) }
        }

        SequentialAnimation {
            id: shake
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 10; duration: 80 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -6; duration: 70 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 0; duration: 60 }
        }

        Column {
            id: form
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 28 }
            spacing: 14

            // Click or Shift+Tab to sign in as someone else
            TextInput {
                id: user
                width: parent.width
                horizontalAlignment: TextInput.AlignHCenter
                // Qt.UserRole + 1 is the login name; used until SDDM has a last user
                text: userModel.lastUser || userModel.data(userModel.index(0, 0), Qt.UserRole + 1) || ""
                color: root.text
                selectionColor: root.lavender
                selectedTextColor: root.ink
                selectByMouse: true
                clip: true
                font { family: "Inter"; pixelSize: 22; weight: Font.DemiBold }
                KeyNavigation.tab: password
                onAccepted: password.forceActiveFocus()

                Text {
                    anchors.centerIn: parent
                    visible: !user.text && !user.activeFocus
                    text: "Username"
                    color: root.muted
                    font: user.font
                }
            }

            Rectangle {
                width: parent.width
                height: 48
                radius: 24
                color: root.alpha(root.glass, 0.7)
                border {
                    width: 1
                    color: root.failed ? root.rose : root.alpha(root.lavender, password.activeFocus ? 0.55 : 0.18)
                }

                TextInput {
                    id: password
                    anchors { left: parent.left; right: go.left; verticalCenter: parent.verticalCenter; leftMargin: 20; rightMargin: 10 }
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: root.text
                    selectionColor: root.lavender
                    selectedTextColor: root.ink
                    clip: true
                    font { family: "Inter"; pixelSize: 18 }
                    KeyNavigation.backtab: user
                    onAccepted: root.login()
                    onTextEdited: { root.failed = false; root.status = "" }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !password.text
                        text: "Password"
                        color: root.muted
                        font { family: "Inter"; pixelSize: 16 }
                    }
                }

                Rectangle {
                    id: go
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 6 }
                    width: 36; height: 36; radius: 18
                    opacity: goArea.containsMouse ? 1 : 0.9
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: root.lavender }
                        GradientStop { position: 1; color: root.slate }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "\uf061"
                        color: root.ink
                        font { family: "Font Awesome 7 Free"; pixelSize: 15; weight: Font.Black }
                    }
                    MouseArea {
                        id: goArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.login()
                    }
                }
            }

            Text {
                width: parent.width
                height: 18
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.status || (keyboard.capsLock ? "Caps Lock is on" : "")
                color: root.failed || (!root.status && keyboard.capsLock) ? root.rose : root.muted
                font { family: "Inter"; pixelSize: 14 }
            }
        }
    }

    // ---------- Session picker, only when there is a choice ----------
    Rectangle {
        visible: primaryScreen && sessionModel.rowCount() > 1
        anchors { left: parent.left; bottom: parent.bottom; margins: 28 * root.zoom }
        scale: root.zoom
        transformOrigin: Item.BottomLeft
        width: sessionName.implicitWidth + 36
        height: 44
        radius: 22
        color: root.alpha(root.glass, 0.75)
        border { width: 1; color: root.alpha(root.lavender, 0.2) }
        Text {
            id: sessionName
            anchors.centerIn: parent
            // Qt.UserRole + 4 is the session's name
            text: sessionModel.data(sessionModel.index(root.session, 0), Qt.UserRole + 4) || "Session"
            color: sessionArea.containsMouse ? root.text : root.muted
            font { family: "Inter"; pixelSize: 15 }
        }
        MouseArea {
            id: sessionArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.session = (root.session + 1) % sessionModel.rowCount()
        }
    }

    // ---------- Power island ----------
    component PowerButton: Text {
        id: button
        property color hoverColor: root.lavender
        signal clicked()
        width: 40; height: 44
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: area.containsMouse ? hoverColor : root.muted
        font { family: "Font Awesome 7 Free"; pixelSize: 17; weight: Font.Black }
        Behavior on color { ColorAnimation { duration: 200 } }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    Rectangle {
        visible: primaryScreen && power.width > 0
        anchors { right: parent.right; bottom: parent.bottom; margins: 28 * root.zoom }
        scale: root.zoom
        transformOrigin: Item.BottomRight
        width: power.width + 20
        height: 44
        radius: 22
        color: root.alpha(root.glass, 0.75)
        border { width: 1; color: root.alpha(root.lavender, 0.2) }
        Row {
            id: power
            anchors.centerIn: parent
            PowerButton { text: "\uf186"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
            PowerButton { text: "\uf01e"; visible: sddm.canReboot; onClicked: sddm.reboot() }
            PowerButton { text: "\uf011"; visible: sddm.canPowerOff; hoverColor: root.rose; onClicked: sddm.powerOff() }
        }
    }

    Component.onCompleted: if (primaryScreen) (user.text ? password : user).forceActiveFocus()
}
