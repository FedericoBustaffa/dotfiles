pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "./theme"
import "./theme/Palette.js" as Palette

ShellRoot {
    id: root

    readonly property string fontFamily: "JetBrainsMono Nerd Font Propo"
    readonly property color accent: Theme.accent
    readonly property var actions: [
        { label: "Shutdown", key: Qt.Key_S, hint: "S", icon: "\uf011", command: [Quickshell.env("HOME") + "/dotfiles/scripts/pre_poweroff.sh"] },
        { label: "Reboot", key: Qt.Key_R, hint: "R", icon: "\uf021", command: ["systemctl", "reboot"] },
        { label: "Suspend", key: Qt.Key_U, hint: "U", icon: "\uf186", command: ["systemctl", "suspend"] },
        { label: "Log Out", key: Qt.Key_E, hint: "E", icon: "\uf08b", command: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { label: "Lock Screen", key: Qt.Key_L, hint: "L", icon: "\uf023", command: ["loginctl", "lock-session"] }
    ]
    property int selectedIndex: actions.length - 1

    function runAction(action): void {
        Quickshell.execDetached(action.command);
        Qt.quit();
    }

    function handleKey(event): void {
        const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
        const left = event.key === Qt.Key_Left;
        const right = event.key === Qt.Key_Right;
        if (event.key === Qt.Key_Escape) {
            Palette.dismissFromKeyboard();
        } else if (left || right) {
            selectedIndex = (selectedIndex + (left ? -1 : 1) + actions.length) % actions.length;
        } else if (!event.isAutoRepeat) {
            const index = enter ? selectedIndex : actions.findIndex(action => action.key === event.key);
            if (index >= 0)
                runAction(actions[index]);
        }
        event.accepted = true;
    }

    PanelWindow {
        screen: Quickshell.screens.find(screen => screen.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0] ?? null
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.powerScrim
        WlrLayershell.namespace: "power-menu"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        Item {
            id: surface
            anchors.fill: parent
            focus: true
            Keys.onPressed: event => root.handleKey(event)

            TapHandler {
                onTapped: point => {
                    if (!card.contains(card.mapFromItem(surface, point.position)))
                        Qt.quit();
                }
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                radius: 18
                color: Theme.background
                border.color: Theme.outline
                width: Math.min(820, surface.width - 32)
                height: content.implicitHeight + 40

                ColumnLayout {
                    id: content
                    anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }

                    RowLayout {
                        Layout.fillWidth: true
                        uniformCellSizes: true
                        spacing: 18

                        Repeater {
                            model: root.actions

                            delegate: Button {
                                id: tile
                                required property var modelData
                                required property int index
                                readonly property bool selected: index === root.selectedIndex

                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                implicitHeight: 120
                                z: selected ? 1 : 0
                                padding: 0
                                text: modelData.label
                                focusPolicy: Qt.NoFocus
                                hoverEnabled: true
                                onHoveredChanged: if (hovered) root.selectedIndex = index
                                onClicked: root.runAction(modelData)
                                background: null

                                contentItem: Rectangle {
                                    radius: 12
                                    color: tile.down ? Theme.surface("#39434a") : tile.selected ? Theme.selectedButton : Theme.raised
                                    border.width: tile.selected ? 2 : 1
                                    border.color: tile.selected ? root.accent : Theme.surface("#3b3d46")
                                    transformOrigin: Item.Center
                                    scale: tile.down ? 1.03 : tile.selected ? 1.06 : 1
                                    Behavior on scale { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } }
                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    ColumnLayout {
                                        anchors { fill: parent; margins: 8 }
                                        spacing: 5

                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: tile.modelData.icon
                                            font { family: root.fontFamily; pixelSize: 30 }
                                            color: tile.selected ? root.accent : Theme.foreground
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            horizontalAlignment: Text.AlignHCenter
                                            text: tile.text
                                            elide: Text.ElideRight
                                            font { family: root.fontFamily; pixelSize: Theme.menuBodyFontSize; bold: true }
                                            color: Theme.menuText(tile.selected)
                                        }

                                        Rectangle {
                                            Layout.alignment: Qt.AlignHCenter
                                            implicitWidth: 26
                                            implicitHeight: 22
                                            radius: 5
                                            color: tile.selected ? Theme.selectedButton : Theme.surface("#30323b")

                                            Text {
                                                anchors.centerIn: parent
                                                text: tile.modelData.hint
                                                font { family: root.fontFamily; pixelSize: Theme.bodyFontSize; bold: true }
                                                color: Theme.menuText(tile.selected)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                }
            }
        }
    }
}
