pragma Singleton
import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Services.Mpris
import qs

// The workspaces of both monitors and how their windows are tiled. Focus and visibility come from
// Quickshell.I3; the tiling comes from sway's tree, re-read on window and workspace events only.
Singleton {
    id: root

    // workspace number -> its tiling (see `simplify`); workspaces without windows are absent
    property var layouts: ({})

    // playing or paused; the player is gone once Spotify is closed
    readonly property bool spotifyOpen: Mpris.players.values.some(p =>
        p.dbusName === "org.mpris.MediaPlayer2.spotify" || p.identity === "Spotify")

    // the right monitor's workspaces as the rail lists them
    readonly property var railRight: Config.rightWorkspaces.filter(n => n !== Config.spotifyWorkspace || spotifyOpen)

    // workspace number -> { number, state, layout }; state is focused | visible | occupied | empty,
    // where visible means shown on the monitor that does not have the focus
    readonly property var all: {
        const result = {};

        for (const number of [...Config.leftWorkspaces, ...Config.rightWorkspaces]) {
            const workspace = I3.workspaces.values.find(w => w.num === number);
            const layout = root.layouts[number] ?? null;

            result[number] = {
                number,
                layout,
                state: workspace?.focused ? "focused"
                    : workspace?.active ? "visible"
                    : layout !== null ? "occupied"
                    : "empty",
            };
        }

        return result;
    }

    // `workspace number` goes to the workspace with that number whatever its name, and creates it
    // under the given name otherwise. The sway config names them "4:4", so a bare 4 would create a
    // second workspace 4 that $mod+4 does not reach. Spotify's is named after its glyph instead.
    function focus(number) {
        const label = number === Config.spotifyWorkspace ? "\uf1bc" : number;
        I3.dispatch(`workspace number "${number}:${label}"`);
    }

    // a sway container as { vertical, parts: [{ share, node }] }, a window as {}, nothing as null
    function simplify(container) {
        const children = (container.nodes ?? [])
            .map(child => ({ share: child.percent ?? 0, node: root.simplify(child) }))
            .filter(part => part.node !== null);

        if (children.length === 0) return container.pid !== undefined ? {} : null;
        if (children.length === 1) return children[0].node;

        // tabbed and stacked windows all cover the whole container; draw them side by side
        const split = container.layout === "splith" || container.layout === "splitv";
        const total = children.reduce((sum, part) => sum + part.share, 0);
        const even = !split || total <= 0;

        return {
            vertical: container.layout === "splitv" || container.layout === "stacked",
            parts: children.map(part => ({
                share: even ? 1 / children.length : part.share / total,
                node: part.node,
            })),
        };
    }

    // floating windows only count on a workspace without tiled ones; our own launcher never does
    function layoutOf(workspace) {
        const tiled = root.simplify({ layout: workspace.layout, nodes: workspace.nodes });
        if (tiled !== null) return tiled;

        const floating = (workspace.floating_nodes ?? []).filter(w => !/quickshell/i.test(w.app_id ?? ""));
        return root.simplify({ layout: "tabbed", nodes: floating });
    }

    function readTree(tree) {
        const layouts = {};

        for (const output of tree.nodes) {
            for (const workspace of output.nodes) {
                const layout = workspace.type === "workspace" ? root.layoutOf(workspace) : null;
                if (layout !== null) layouts[workspace.num] = layout;
            }
        }

        // most events leave the tiling alone; do not repaint for those
        if (JSON.stringify(layouts) !== JSON.stringify(root.layouts)) root.layouts = layouts;
    }

    I3IpcListener {
        subscriptions: ["window", "workspace"]

        // titles change all the time (terminals, browsers) and never move a window
        onIpcEvent: event => {
            if (!/"change":\s*"(title|mark|urgent)"/.test(event.data)) settle.restart();
        }
    }

    // one read for a burst of events, once sway has applied the new tiling
    Timer {
        id: settle
        interval: 60
        onTriggered: tree.running = true
    }

    Process {
        id: tree
        command: ["swaymsg", "-r", "-t", "get_tree"]
        running: true

        stdout: StdioCollector {
            id: treeOut

            onStreamFinished: {
                try {
                    root.readTree(JSON.parse(treeOut.text));
                } catch (e) {
                    console.warn("cannot read sway's tree:", e);
                }
            }
        }
    }
}
