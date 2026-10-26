# Patches for ATP's system tray popups (contents/ui/ExpandedRepresentation.qml).
#
# Gives the clipboard's tray popup its own, much larger size; the tray
# otherwise squeezes every popup into the same ~300px box.
# Run as: perl -0pi systray.pl contents/ui/ExpandedRepresentation.qml
my $big = 'witherClipboard ? Kirigami.Units.iconSizes.small * 40 : ';
s/^(    property int flyoutHeight: )(hiddenItemsView\.visible \?)/$1$big$2/m
  or die "systray: flyoutHeight anchor moved";
s/(flyoutHeight = Qt\.binding\(\(\) => )(hiddenItemsView\.visible \?)/$1$big$2/
  or die "systray: updateHeight anchor moved";
s/^(    property int intendedWidth: )/$1witherClipboard ? Kirigami.Units.iconSizes.small * 35 : /m
  or die "systray: intendedWidth anchor moved";
s/^(    property bool shownDialog: dialog\.visible\n)/$1    readonly property bool witherClipboard: !hiddenItemsView.visible
        && (container.activeApplet?.plasmoid?.pluginName ?? "") === "org.kde.plasma.clipboard"\n/m
  or die "systray: shownDialog anchor moved";

# A "Clear all" link next to the footer link of the notifications popup,
# in the same Win7 link style. It runs the applet's own "Clear All
# Notifications" action, which upstream only shows outside the tray.
my $clear = <<'QML';
        Text {
            id: witherClearAll

            readonly property var action: {
                const a = systemTrayState.activeApplet;
                if (!a || a.plasmoid.pluginName !== "io.gitgud.wackyideas.notifications") return null;
                const actions = a.plasmoid.contextualActions;
                for (let i = 0; i < actions.length; ++i) {
                    if (actions[i].icon.name === "edit-clear-history") return actions[i];
                }
                return null;
            }

            visible: action !== null && action.visible
            Layout.leftMargin: Kirigami.Units.largeSpacing * 2
            Layout.bottomMargin: Kirigami.Units.smallSpacing
            color: "#0066cc"
            verticalAlignment: Qt.AlignVCenter
            text: i18nd("plasma_applet_org.kde.plasma.notifications", "Clear All Notifications")
            font.underline: witherClearAllArea.containsMouse

            MouseArea {
                id: witherClearAllArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: witherClearAll.action.trigger()
            }
        }

QML
s/^(        Item \{\n            id: paddingRight\n)/$clear$1/m
  or die "systray: footer anchor moved";

# The clipboard's "All History" / "Starred Only" tabs are hidden until
# something has been starred. They live in Plasma's own clipboard module,
# which can't be overridden, so when the clipboard popup opens its tab bar
# is found and shown from here.
my $tabs = <<'QML';
    function witherShowClipboardTabs(item) {
        if (!item) return false;
        if (String(item).indexOf("TabBar") === 0 && item.count === 2) {
            item.visible = true;
            return true;
        }
        const kids = item.children;
        for (let i = 0; i < kids.length; ++i) {
            if (witherShowClipboardTabs(kids[i])) return true;
        }
        return false;
    }
    onWitherClipboardChanged: if (witherClipboard) {
        Qt.callLater(() => witherShowClipboardTabs(container.activeApplet.fullRepresentationItem));
    }
QML
s/^(    property bool shownDialog: dialog\.visible\n)/$tabs$1/m
  or die "systray: clipboard tabs anchor moved";
