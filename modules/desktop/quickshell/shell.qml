import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.SystemTray
// @ pragma UseQApplication
PanelWindow {
    id: bar
    implicitHeight: 26
    anchors {
        top: true
        left: true
        right: true
    }
    color: "#282828"
    property string fontName: "Iosevka Nerd Font"
    property string fgCream: "#ebdbb2"
    property string bgDark: "#282828"
    property var activeTags: [1]
    property string layoutSymbol: "T"
    property string activeTitle: ""
    Process {
        command: ["mmsg", "watch", "all-monitors"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    let json = JSON.parse(data);
                    let primary = json.monitors[0];
                    bar.layoutSymbol = primary.layout_symbol || "T";
                    bar.activeTags = primary.active_tags || [1];
                    bar.activeTitle = (primary.active_client && primary.active_client.title) ? primary.active_client.title : "";
                } catch (e) {}
            }
        }
    }
    Process {
        id: pavuProc
        command: ["pavucontrol"]
    }
    property string volText: "100%"
    property string volIcon: "󰕾"
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: volProc.running = true
    }
    Process {
        id: volProc
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                let out = text.trim();
                if (out.includes("[MUTED]")) {
                    bar.volIcon = "󰝟";
                    bar.volText = "MUTED";
                } else {
                    let match = out.match(/[\d\.]+/);
                    if (match) {
                        let num = parseFloat(match[0]);
                        let pct = Math.round(num * 100);
                        bar.volText = pct + "%";
                        bar.volIcon = "󰕾";
                    }
                }
            }
        }
    }
    property string netIcon: "󰤭"
    property string netText: "Off"
    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: netProc.running = true
    }
    Process {
        id: netProc
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE dev 2>/dev/null | grep ':connected' | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                let out = text.trim();
                if (out.startsWith("wifi")) {
                    bar.netIcon = "󰤨";
                    bar.netText = "WiFi";
                } else if (out.startsWith("ethernet")) {
                    bar.netIcon = "󰌘";
                    bar.netText = "Eth";
                } else {
                    bar.netIcon = "󰤭";
                    bar.netText = "Off";
                }
            }
        }
    }
    Process {
        id: netCmd
        command: ["alacritty", "-e", "nmtui"]
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 0
        anchors.rightMargin: 10
        spacing: 12
        RowLayout {
            spacing: 0
            Repeater {
                model: 9
                delegate: Rectangle {
                    required property int index
                    property int tagNum: index + 1
                    property bool isActive: bar.activeTags.includes(tagNum)
                    implicitWidth: 26
                    implicitHeight: 28
                    radius: 0
                    color: isActive ? bar.fgCream : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: parent.tagNum.toString()
                        font.family: bar.fontName
                        font.pixelSize: 15
                        font.bold: parent.isActive
                        color: parent.isActive ? bar.bgDark : bar.fgCream
                    }
                }
            }
            Text {
                text: "[" + bar.layoutSymbol + "]"
                font.family: bar.fontName
                font.pixelSize: 15
                font.bold: true
                color: bar.fgCream
                Layout.leftMargin: 8
            }
        }
        Item {
            Layout.fillWidth: true
        }
        Text {
            anchors.centerIn: parent
            text: bar.activeTitle
            font.family: bar.fontName
            font.pixelSize: 15
            color: bar.fgCream
            elide: Text.ElideRight
            maximumLineCount: 1
            width: Math.min(implicitWidth, parent.width - 550)
            horizontalAlignment: Text.AlignHCenter
        }
        RowLayout {
            spacing: 14
            RowLayout {
                spacing: 6
                Repeater {
                    model: SystemTray.items
                    delegate: Item {
                        implicitWidth: 20
                        implicitHeight: 20
                        IconImage {
                            anchors.fill: parent
                            source: modelData.icon || ""
                        }
                        QsMenuAnchor {
                            id: menuAnchor
                            menu: modelData.menu
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                let globalPos = mapToItem(null, mouse.x, mouse.y);
                                let gx = Math.round(globalPos.x);
                                let gy = Math.round(globalPos.y);
                                if (mouse.button === Qt.LeftButton) {
                                    modelData.activate(gx, gy);
                                } else if (mouse.button === Qt.RightButton) {
                                    if (modelData.hasMenu) {
                                        menuAnchor.open();
                                    } else {
                                        modelData.contextMenu(gx, gy);
                                    }
                                } else if (mouse.button === Qt.MiddleButton) {
                                    modelData.secondaryActivate(gx, gy);
                                }
                            }
                        }
                    }
                }
            }
            MouseArea {
                implicitWidth: netLayout.implicitWidth
                implicitHeight: 28
                cursorShape: Qt.PointingHandCursor
                onClicked: netCmd.running = true
                RowLayout {
                    id: netLayout
                    anchors.centerIn: parent
                    spacing: 4
                    Text {
                        text: bar.netIcon
                        font.family: bar.fontName
                        font.pixelSize: 15
                        color: bar.fgCream
                    }
                    Text {
                        text: bar.netText
                        font.family: bar.fontName
                        font.pixelSize: 14
                        color: bar.fgCream
                    }
                }
            }
            Rectangle {
                implicitWidth: audioLayout.implicitWidth + 4
                implicitHeight: 28
                color: "transparent"
                RowLayout {
                    id: audioLayout
                    anchors.centerIn: parent
                    spacing: 4
                    Text {
                        text: bar.volIcon
                        font.family: bar.fontName
                        font.pixelSize: 15
                        color: bar.fgCream
                    }
                    Text {
                        text: bar.volText
                        font.family: bar.fontName
                        font.pixelSize: 14
                        color: bar.fgCream
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pavuProc.running = true
                }
            }
            Item {
                implicitWidth: clockText.implicitWidth
                implicitHeight: 28
                Text {
                    id: clockText
                    anchors.centerIn: parent
                    font.family: bar.fontName
                    font.pixelSize: 15
                    font.bold: true
                    color: bar.fgCream
                    property bool isHovered: clockMouseArea.containsMouse
                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        triggeredOnStart: true
                        onTriggered: {
                            let now = new Date();
                            clockText.text = clockText.isHovered
                              ? Qt.formatDateTime(now, "dd.MM.yy  HH:mm")
                              : Qt.formatDateTime(now, "HH:mm");
                        }
                    }
                    onIsHoveredChanged: {
                        let now = new Date();
                        clockText.text = isHovered
                          ? Qt.formatDateTime(now, "dd.MM.yy  HH:mm")
                          : Qt.formatDateTime(now, "HH:mm");
                    }
                }
                MouseArea {
                    id: clockMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                }
            }
        }
    }
}
