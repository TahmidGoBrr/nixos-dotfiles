import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.Notifications

//@ pragma UseQApplication
//@ pragma IconTheme Adwaita

Scope {
    id: root

    // =========================================================================
    // 1. DATA MODELS & SERVER BACKENDS
    // =========================================================================
    ListModel {
        id: notifHistory
    }

    NotificationServer {
        id: notifServer
        actionsSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true;
            notifHistory.insert(0, {
                "summary": n.summary || "",
                "body": n.body || "",
                "appName": n.appName || "Notification",
                "urgency": n.urgency,
                "time": Qt.formatDateTime(new Date(), "HH:mm")
            });
        }
    }

    IpcHandler {
        target: "notifications"
        function toggle() {
            notifCenter.centerOpen = !notifCenter.centerOpen;
        }
        function show() {
            notifCenter.centerOpen = true;
        }
        function hide() {
            notifCenter.centerOpen = false;
        }
    }

    // =========================================================================
    // 2. WINDOW CONFIGURATIONS (POPUPS & CENTER DRAWER)
    // =========================================================================
    PanelWindow {
        id: popupsWindow
        implicitWidth: 360
        implicitHeight: popupColumn.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            right: true
        }
        margins {
            top: 34
            right: 12
        }

        ColumnLayout {
            id: popupColumn
            width: parent.width
            spacing: 8

            Repeater {
                model: notifServer.trackedNotifications
                delegate: Rectangle {
                    id: card
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: cardLayout.implicitHeight + 16
                    radius: 0
                    color: Theme.base00
                    border.width: 1
                    border.color: modelData.urgency === NotificationUrgency.Critical ? Theme.base08 : Theme.base0E

                    Timer {
                        interval: 5000
                        running: modelData.urgency !== NotificationUrgency.Critical
                        repeat: false
                        onTriggered: card.modelData.dismiss()
                    }

                    RowLayout {
                        id: cardLayout
                        anchors {
                            fill: parent
                            margins: 8
                        }
                        spacing: 10

                        Image {
                            Layout.preferredWidth: 32
                            Layout.preferredHeight: 32
                            Layout.alignment: Qt.AlignTop
                            source: card.modelData.image || card.modelData.appIcon || ""
                            visible: source !== ""
                            fillMode: Image.PreserveAspectFit
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: card.modelData.summary || ""
                                font.family: bar.fontName
                                font.pixelSize: 13
                                font.bold: true
                                color: bar.fgCream
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: card.modelData.body || ""
                                font.family: bar.fontName
                                font.pixelSize: 12
                                color: bar.fgCream
                                wrapMode: Text.Wrap
                                visible: text !== ""
                                Layout.fillWidth: true
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.modelData.dismiss()
                    }
                }
            }
        }
    }
    PanelWindow {
        id: notifCenter
        property bool centerOpen: false
        visible: centerOpen
        implicitWidth: 340
        // Dynamically size based on history list content height
        implicitHeight: notifHistory.count === 0 ? 90 : Math.min(500, historyList.contentHeight + 56)
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors {
            top: true
            right: true
        }
        margins {
            top: 32
            right: 10
        }

        Rectangle {
            anchors.fill: parent
            radius: 0
            color: Theme.base00
            border.width: 1
            border.color: Theme.base0E

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Notifications"
                        font.family: bar.fontName
                        font.pixelSize: 15
                        font.bold: true
                        color: bar.fgCream
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "Clear All"
                        font.family: bar.fontName
                        font.pixelSize: 12
                        color: Theme.base08
                        visible: notifHistory.count > 0

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: notifHistory.clear()
                        }
                    }
                }

                Text {
                    text: "No Notifications"
                    font.family: bar.fontName
                    font.pixelSize: 13
                    color: Theme.base04
                    visible: notifHistory.count === 0
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 12
                    Layout.bottomMargin: 12
                }

                ListView {
                    id: historyList
                    visible: notifHistory.count > 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 8
                    model: notifHistory

                    delegate: Rectangle {
                        required property int index
                        required property string summary
                        required property string body
                        required property string appName
                        required property string time

                        width: historyList.width
                        implicitHeight: itemCol.implicitHeight + 16
                        radius: 0
                        color: Theme.base00
                        border.width: 1
                        border.color: Theme.base01

                        ColumnLayout {
                            id: itemCol
                            anchors {
                                fill: parent
                                margins: 8
                            }
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: appName
                                    font.family: bar.fontName
                                    font.pixelSize: 11
                                    color: Theme.base0D
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: time
                                    font.family: bar.fontName
                                    font.pixelSize: 11
                                    color: Theme.base04
                                }

                                Text {
                                    text: "✕"
                                    font.family: bar.fontName
                                    font.pixelSize: 11
                                    color: Theme.base08
                                    Layout.leftMargin: 6

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: notifHistory.remove(index)
                                    }
                                }
                            }

                            Text {
                                text: summary
                                font.family: bar.fontName
                                font.pixelSize: 13
                                font.bold: true
                                color: bar.fgCream
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: body
                                font.family: bar.fontName
                                font.pixelSize: 12
                                color: bar.fgCream
                                wrapMode: Text.Wrap
                                visible: text !== ""
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }
        }
    }
    // =========================================================================
    // 3. MAIN TOP PANEL WINDOW
    // =========================================================================
    PanelWindow {
        id: bar

        // --- Window Configuration ---
        implicitHeight: 26
        color: Theme.base00
        anchors {
            top: true
            left: true
            right: true
        }

        // --- Theme & State Properties ---
        property string fontName: Theme.font
        property string fgCream: Theme.base05
        property string bgDark: Theme.base00
        property var activeTags: [1]
        property string layoutSymbol: "T"
        property string activeTitle: ""
        property string volText: "100%"
        property string volIcon: "󰕾"
        property string netIcon: "󰤭"
        property string netText: "Off"
        property string batIcon: "󰁹"
        property string batText: "100%"
        property color batColor: fgCream
        property bool hasBat: false
        property string profName: "balanced"
        property string profIcon: "󰾅"
        property bool autoSaverActive: false
        property string targetProf: ""

        // --- Backend Data Processes & Timers ---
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

        Timer {
            interval: 5000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: batProc.running = true
        }

        Process {
            id: batProc
            command: ["/run/current-system/sw/bin/sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -d \"$b\" ] || continue; cat \"$b/capacity\" \"$b/status\" 2>/dev/null; break; done"]
            stdout: StdioCollector {
                onStreamFinished: {
                    let lines = text.trim().split("\n");
                    if (lines.length >= 2 && lines[0] !== "") {
                        bar.hasBat = true;
                        let pct = parseInt(lines[0], 10);
                        let status = lines[1].trim();
                        let pluggedIn = (status === "Charging" || status === "Full");
                        bar.batText = pct + "%";

                        let wantSaver = (pct <= 20 && !pluggedIn);
                        if (wantSaver !== bar.autoSaverActive) {
                            bar.autoSaverActive = wantSaver;
                            bar.targetProf = wantSaver ? "power-saver" : "balanced";
                            profAuto.running = true;
                        }

                        if (pluggedIn) {
                            bar.batIcon = "󰂄";
                            bar.batColor = Theme.base0B;
                        } else if (pct <= 15) {
                            bar.batIcon = "󰂃";
                            bar.batColor = Theme.base08;
                        } else if (pct <= 30) {
                            bar.batIcon = "󰁼";
                            bar.batColor = Theme.base0A;
                        } else if (pct <= 60) {
                            bar.batIcon = "󰁾";
                            bar.batColor = bar.fgCream;
                        } else if (pct <= 85) {
                            bar.batIcon = "󰂁";
                            bar.batColor = bar.fgCream;
                        } else {
                            bar.batIcon = "󰁹";
                            bar.batColor = bar.fgCream;
                        }
                    } else {
                        bar.hasBat = false;
                    }
                }
            }
        }

        Timer {
            interval: 5000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: profProc.running = true
        }

        Process {
            id: profProc
            command: ["/run/current-system/sw/bin/powerprofilesctl", "get"]
            stdout: StdioCollector {
                onStreamFinished: {
                    let p = text.trim();
                    if (p === "performance") {
                        bar.profName = "P";
                        bar.profIcon = "󱓞";
                    } else if (p === "power-saver") {
                        bar.profName = "S";
                        bar.profIcon = "󰌪";
                    } else {
                        bar.profName = "B";
                        bar.profIcon = "󰾅";
                    }
                }
            }
        }

        Process {
            id: profCmd
            command: ["/run/current-system/sw/bin/sh", "-c", "cur=$(/run/current-system/sw/bin/powerprofilesctl get 2>/dev/null); " + "case \"$cur\" in " + "  balanced) next=performance;; " + "  performance) next=power-saver;; " + "  *) next=balanced;; " + "esac; " + "/run/current-system/sw/bin/powerprofilesctl set \"$next\" 2>/dev/null"]
            onExited: profProc.running = true
        }

        Process {
            id: profAuto
            command: ["/run/current-system/sw/bin/powerprofilesctl", "set", bar.targetProf]
            onExited: profProc.running = true
        }

        // --- Main Bar Layout ---
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 0
            anchors.rightMargin: 10
            spacing: 12

            // -----------------------------------------------------------------
            // Left Side: Workspace Tags & Layout Indicator
            // -----------------------------------------------------------------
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

            // -----------------------------------------------------------------
            // Center Module: Window Title (Safe limit capped at 40 chars)
            // -----------------------------------------------------------------
            Text {
                anchors.centerIn: parent
                text: {
                    var title = bar.activeTitle || "";
                    var maxLen = 40;
                    return title.length > maxLen ? title.substring(0, maxLen) + "…" : title;
                }
                font.family: bar.fontName
                font.pixelSize: 15
                color: bar.fgCream
                elide: Text.ElideRight
                maximumLineCount: 1
                width: Math.min(implicitWidth, parent.width - 750)
                horizontalAlignment: Text.AlignHCenter
            }

            // -----------------------------------------------------------------
            // Right Side Modules
            // -----------------------------------------------------------------
            RowLayout {
                spacing: 14

                // 1. System Tray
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

                // 2. Notification History Button
                MouseArea {
                    implicitWidth: notifLayout.implicitWidth + 4
                    implicitHeight: 28
                    cursorShape: Qt.PointingHandCursor
                    onClicked: notifCenter.centerOpen = !notifCenter.centerOpen

                    RowLayout {
                        id: notifLayout
                        anchors.centerIn: parent
                        spacing: 4
                        Text {
                            text: notifHistory.count > 0 ? "󰂚" : "󰂜"
                            font.family: bar.fontName
                            font.pixelSize: 15
                            color: notifHistory.count > 0 ? Theme.base0A : bar.fgCream
                        }
                        Text {
                            text: notifHistory.count.toString()
                            font.family: bar.fontName
                            font.pixelSize: 13
                            font.bold: true
                            color: bar.fgCream
                            visible: notifHistory.count > 0
                        }
                    }
                }

                // 3. Network Status Module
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

                // 4. Battery Status Module
                RowLayout {
                    visible: bar.hasBat
                    spacing: 4
                    Text {
                        text: bar.batIcon
                        font.family: bar.fontName
                        font.pixelSize: 15
                        color: bar.batColor
                    }
                    Text {
                        text: bar.batText
                        font.family: bar.fontName
                        font.pixelSize: 14
                        color: bar.fgCream
                    }
                }
                // 5. Power Profile Module
                MouseArea {
                    implicitWidth: profLayout.implicitWidth + 4
                    implicitHeight: 28
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        profCmd.running = true;
                    }
                    RowLayout {
                        id: profLayout
                        anchors.centerIn: parent
                        spacing: 4
                        Text {
                            text: bar.profIcon
                            font.family: bar.fontName
                            font.pixelSize: 15
                            color: bar.fgCream
                        }
                        Text {
                            text: bar.profName
                            font.family: bar.fontName
                            font.pixelSize: 14
                            color: bar.fgCream
                        }
                    }
                }
                // 6. Volume Status Module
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

                // 7. Clock Module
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
                                clockText.text = clockText.isHovered ? Qt.formatDateTime(now, "dd.MM.yy  HH:mm") : Qt.formatDateTime(now, "HH:mm");
                            }
                        }
                        onIsHoveredChanged: {
                            let now = new Date();
                            clockText.text = isHovered ? Qt.formatDateTime(now, "dd.MM.yy  HH:mm") : Qt.formatDateTime(now, "HH:mm");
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
}
