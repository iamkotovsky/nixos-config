pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Polkit

// The polkit authentication agent: system services (udisks, fwupd, systemd,
// NetworkManager) ask it for the password before a privileged action, and
// windows/AuthPrompt shows the request on the screen in use. A wrong password
// starts a fresh attempt by itself (`failed` fires); the request ends when it
// succeeds or is cancelled, and `flow` goes null. The message is kept after
// that, so the card doesn't empty while it leaves.
Singleton {
    id: root

    readonly property AuthFlow flow: agent.flow
    readonly property bool active: agent.isActive
    // The screen showing the request, fixed when it starts.
    property string screen: ""
    property string message: ""
    // The password was sent and PAM is checking it.
    readonly property bool checking: flow !== null && !flow.isResponseRequired && !flow.isCompleted

    signal failed

    function submit(text) {
        if (root.flow && root.flow.isResponseRequired)
            root.flow.submit(text);
    }

    function cancel() {
        if (root.flow)
            root.flow.cancelAuthenticationRequest();
    }

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            root.message = agent.flow.message;
            root.screen = NiriEvents.focusedOutput;
            // Both take the keyboard; the prompt needs it.
            Launcher.close();
            ControlCenter.close();
        }
    }

    Connections {
        target: agent.flow

        function onAuthenticationFailed() {
            root.failed();
        }
    }
}
