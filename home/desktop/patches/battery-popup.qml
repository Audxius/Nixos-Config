        readonly property int flyoutImplicitHeight: dialogItem.contentItem.implicitHeight

        // wither: on the panel (outside the tray, which draws this itself)
        // give the popup the tray's white flyout look and a compact size;
        // otherwise Plasma opens a huge see-through dialog
        readonly property bool witherOnPanel: Plasmoid.configuration.showPercentage
        Layout.preferredWidth: witherOnPanel ? flyoutIntendedWidth + Kirigami.Units.largeSpacing * 2 : -1
        Layout.minimumWidth: Layout.preferredWidth
        Layout.maximumWidth: Layout.preferredWidth
        Layout.preferredHeight: witherOnPanel ? flyoutImplicitHeight + Kirigami.Units.largeSpacing * 2 : -1
        Layout.minimumHeight: Layout.preferredHeight
        Layout.maximumHeight: Layout.preferredHeight
        padding: witherOnPanel ? Kirigami.Units.largeSpacing : 0
        background: Rectangle {
            visible: dialogItem.witherOnPanel
            color: "#ffffff"
            radius: 2
        }
