pragma Singleton

import Quickshell
import Quickshell.Wayland
import Quickshell.WindowManager

Singleton {
    id: root

    readonly property string winTitle: ToplevelManager.activeToplevel?.title || "Quickshell"

    readonly property var workspaces: [...WindowManager.windowsets].filter(ws => ws.shouldDisplay).sort((a, b) => a.coordinates[1] - b.coordinates[1])

    function goToWorkspace(n: int): void {
        const ws = root.workspaces[n];
        if (ws?.canActivate) {
            ws.activate();
        }
    }
}
