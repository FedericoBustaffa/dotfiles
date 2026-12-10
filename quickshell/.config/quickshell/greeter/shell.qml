import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Greetd

// Self-contained: a system greeter must not import code or settings from a user's home.
ShellRoot {
    id: root
    readonly property bool preview: Quickshell.env("QS_GREETER_PREVIEW") === "1" || !Greetd.available
    property bool prompting: false
    property bool echo: false
    property string prompt: ""
    property string notice: ""
    readonly property bool initial: preview || Greetd.state === GreetdState.Inactive

    // Match the dock's Original palette without reading a user's theme before login.
    readonly property color accent: "#8dccad"
    readonly property color ink: "#edf4ef"
    readonly property color secondary: "#afc1b6"

    component LoginField: TextField {
        id: field
        Layout.fillWidth: true
        implicitHeight: 58
        leftPadding: 20
        rightPadding: 20
        font.pixelSize: 20
        color: root.ink
        placeholderTextColor: root.secondary
        selectionColor: root.accent
        selectedTextColor: "#11261d"
        background: Rectangle {
            radius: 16
            color: "#202c26"
            border.color: field.activeFocus ? root.accent : "#4d6055"
            border.width: field.activeFocus ? 2 : 1
        }
    }

    function submit() {
        if (preview) { Qt.quit(); return; }
        if (prompting) {
            prompting = false;
            Greetd.respond(answer.text);
            answer.clear();
        } else if (initial && account.text.trim()) {
            notice = "";
            Greetd.createSession(account.text.trim());
        }
    }
    Connections {
        target: Greetd
        enabled: !root.preview
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) { root.notice = message; return; }
            answer.clear();
            root.prompt = message;
            root.echo = echoResponse;
            root.prompting = true;
            answer.forceActiveFocus();
        }
        function onStateChanged() {
            if (Greetd.state === GreetdState.Inactive) {
                root.prompting = false;
                answer.clear();
                account.forceActiveFocus();
            }
        }
        function onAuthFailure(message) { root.notice = message || "Sign-in failed. Try again."; }
        function onError(error) { root.notice = error; }
        function onReadyToLaunch() { Greetd.launch(["/usr/bin/start-hyprland"]); }
    }
    FloatingWindow {
        id: window
        title: root.preview ? "Login screen preview" : "Sign in"
        implicitWidth: 860
        implicitHeight: 580
        visible: true
        color: "#101713"
        Shortcut { sequence: "Escape"; onActivated: {
            if (root.preview) Qt.quit();
            else if (Greetd.state === GreetdState.Authenticating) Greetd.cancelSession();
        } }
        // Oversized tonal arcs give the backdrop depth without blur or image assets.
        Item {
            anchors.fill: parent
            clip: true
            Repeater {
                model: ["#172b27", "#1c3732", "#23443f"]
                Rectangle {
                    required property int index
                    required property string modelData
                    width: parent.width * (1.45 - index * 0.21)
                    height: width
                    radius: width / 2
                    x: parent.width * 0.94 - width / 2
                    y: parent.height * 1.05 - height / 2
                    color: modelData
                }
            }
        }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(500, parent.width - 32)
            height: body.implicitHeight + 60
            radius: 32
            color: "#19211d"
            border.color: "#35473d"
            ColumnLayout {
                id: body
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 32 }
                spacing: 16
                Rectangle {
                    implicitWidth: badge.implicitWidth + 32
                    implicitHeight: 34
                    radius: height / 2
                    color: "#294438"
                    Text {
                        id: badge; anchors.centerIn: parent
                        text: "ARCH   /   HYPRLAND"
                        color: root.accent
                        font { pixelSize: 13; weight: Font.DemiBold; letterSpacing: 1.4 }
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: "Welcome back"; color: root.ink
                    font { pixelSize: 42; weight: Font.DemiBold; letterSpacing: -1.2 }
                    wrapMode: Text.Wrap
                }
                Text {
                    Layout.fillWidth: true
                    text: root.preview ? "Preview only · No credentials needed" : root.prompting ? root.prompt : root.initial ? "Enter your account name to sign in." : "Signing in…"
                    textFormat: Text.PlainText; wrapMode: Text.Wrap; color: root.secondary
                    font.pixelSize: 18
                }
                LoginField {
                    id: account
                    visible: root.initial
                    readOnly: root.preview
                    placeholderText: root.preview ? "Example account" : "Account name"
                    Accessible.name: "Account name"
                    focus: !root.preview
                    onAccepted: root.submit()
                }
                LoginField {
                    id: answer
                    visible: root.prompting && !root.preview
                    Accessible.name: root.prompt
                    echoMode: root.echo ? TextInput.Normal : TextInput.Password
                    onAccepted: root.submit()
                }
                Text {
                    Layout.fillWidth: true; visible: !!text; text: root.notice
                    textFormat: Text.PlainText; wrapMode: Text.Wrap; color: "#f0c099"; font.pixelSize: 17
                }
                Button {
                    id: proceed
                    Layout.fillWidth: true
                    implicitHeight: 54
                    hoverEnabled: true
                    background: Rectangle {
                        radius: height / 2
                        color: !proceed.enabled ? "#344038" : proceed.down ? "#71b28f" : proceed.hovered ? "#a4debf" : root.accent
                        border.width: proceed.visualFocus ? 2 : 0
                        border.color: root.ink
                    }
                    contentItem: Text {
                        text: proceed.text
                        color: proceed.enabled ? "#12281d" : root.secondary
                        font { pixelSize: 19; weight: Font.DemiBold }
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    text: root.preview ? "Close preview" : "Continue"
                    enabled: root.preview || root.prompting || (root.initial && !!account.text.trim())
                    onClicked: root.submit()
                }
            }
        }
    }
}
