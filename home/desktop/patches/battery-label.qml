    property alias model: view.model

    // wither: on the panel itself (not the tray), show a tray-sized icon
    // plus the percentage as text, styled like the clock next to it
    readonly property bool witherLabel: Plasmoid.configuration.showPercentage
        && Plasmoid.formFactor === PlasmaCore.Types.Horizontal && root.hasInternalBatteries
    Layout.minimumWidth: witherLabel ? witherRow.implicitWidth + Kirigami.Units.smallSpacing * 2 : -1
    Layout.preferredWidth: Layout.minimumWidth

    Row {
        id: witherRow

        anchors.centerIn: parent
        visible: root.witherLabel
        spacing: Kirigami.Units.smallSpacing

        WorkspaceComponents.BatteryIcon {
            anchors.verticalCenter: parent.verticalCenter
            width: Kirigami.Units.iconSizes.small
            height: width

            active: root.containsMouse
            hasBattery: root.hasCumulative
            percent: root.batteryPercent
            pluggedIn: root.batteryPluggedIn
        }

        PlasmaComponents3.Label {
            anchors.verticalCenter: parent.verticalCenter
            text: i18nc("battery percentage next to the battery icon", "%1%", root.batteryPercent)
            renderType: Text.NativeRendering
            font.hintingPreference: Font.PreferFullHinting
            style: Screen.devicePixelRatio >= 2.0 ? Text.Normal : Text.Outline
            styleColor: "transparent"
        }
    }
