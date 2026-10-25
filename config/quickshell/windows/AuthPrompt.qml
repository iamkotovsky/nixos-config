import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../ui"
import "../services"

// The password prompt for a polkit request (services/Auth) on one screen: a
// centred card with what is asking, the password field and a status line.
// Enter authenticates, Esc or the close button cancels. It is modal: clicks
// outside are swallowed rather than cancelling, so a prompt that pops up
// mid-click isn't dismissed by accident. Like the launcher, the window stays
// mapped and only takes input and focus while a request is showing.
PanelWindow {
    id: window

    required property string screenName

    readonly property bool open: Auth.active && Auth.screen === screenName

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: true
    mask: open ? null : passThrough

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-auth"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    BackgroundEffect.blurRegion: card.liveBlurRegion

    Region {
        id: passThrough
    }

    MouseArea {
        anchors.fill: parent
    }

    // Wrong password: clear, shake, and take focus back (the field is
    // disabled, and loses focus, while PAM checks).
    Connections {
        target: Auth
        enabled: window.open

        function onFailed() {
            field.text = "";
            // After clearing: editing the text resets the error.
            field.error = true;
            field.shake();
            Qt.callLater(field.focusInput);
        }
    }

    PopupSurface {
        id: card

        x: Math.round((parent.width - width) / 2)
        y: Math.round((parent.height - height) / 2)
        width: Theme.panelWidth
        height: content.implicitHeight + Theme.spacingLarge * 2
        radius: Theme.radiusLarge
        level: "overlay"
        elevation: "floating"
        shown: window.open
        transformOrigin: Item.Center
        slideFrom: -Theme.spacingSmall

        // An empty field, with the keyboard in it, for every request.
        onShownChanged: {
            if (shown) {
                field.text = "";
                field.error = false;
                field.reveal = false;
                field.focusInput();
            }
        }

        ColumnLayout {
            id: content

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Theme.spacingLarge
            }
            spacing: Theme.spacingSmall

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingMedium

                MaterialIcon {
                    name: "lock"
                    size: Theme.iconSizeLarge
                }

                BarText {
                    Layout.fillWidth: true
                    text: "Authentication required"
                    font.pixelSize: Theme.fontTitle
                    font.bold: true
                    elide: Text.ElideRight
                }

                IconButton {
                    icon: "close"
                    onClicked: Auth.cancel()
                }
            }

            // What is asking, in the requesting service's own words.
            BarText {
                Layout.fillWidth: true
                text: Auth.message
                color: Theme.muted
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
            }

            PasswordField {
                id: field

                Layout.fillWidth: true
                Layout.topMargin: Theme.spacingMedium
                enabled: !Auth.checking
                onAccepted: text => Auth.submit(text)
                onCanceled: Auth.cancel()
            }

            // Checking / wrong password / PAM's own messages. Collapsed while
            // there is nothing to say, so the card has no empty line at the
            // bottom; it grows open (and the centred card with it) when there
            // is, and keeps its last text while it closes.
            BarText {
                id: status

                readonly property var flow: Auth.flow
                readonly property bool error: !Auth.checking && flow !== null && (flow.supplementaryIsError || flow.failed)
                readonly property string message: {
                    if (Auth.checking)
                        return "Checking…";
                    if (flow && flow.supplementaryMessage !== "")
                        return flow.supplementaryMessage;
                    if (flow && flow.failed)
                        return "Wrong password";
                    return "";
                }
                property string last: ""
                // 0 collapsed, 1 open.
                property real reveal: message !== "" ? 1 : 0

                onMessageChanged: {
                    if (message !== "")
                        last = message;
                }

                Layout.fillWidth: true
                Layout.preferredHeight: implicitHeight * reveal
                // Takes back the column spacing above it while collapsed.
                Layout.topMargin: -content.spacing * (1 - reveal)
                opacity: reveal
                clip: true
                text: last
                color: error ? Theme.red : Theme.muted
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight

                Behavior on reveal {
                    Anim {}
                }
            }
        }
    }
}
