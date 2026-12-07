pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// The password store: lists its entries and copies a password or username to the clipboard, which
// is cleared again after `clipboardTtl` if it still holds what we put there. The result is shown in
// the popover, or through notify-send when that was closed in the meantime.
Singleton {
    id: root

    readonly property string store: Quickshell.env("PASSWORD_STORE_DIR") ?? (Quickshell.env("HOME") + "/.password-store")
    readonly property int clipboardTtl: 45000
    readonly property string ungroupedName: "other"   // tab for entries at the top level of the store
    readonly property var hiddenGroups: ["archive"]

    // [{ name, group, label }] sorted by label; `name` is the path pass wants (`tools/github`)
    property var entries: []
    readonly property var groups: [...new Set(entries.map(e => e.group))].sort()

    // the copy in progress, and what it left on the clipboard
    property var entry: null
    property string field: ""   // password | username | code
    property string copied: ""

    readonly property bool busy: pass.running

    // the outcome of the last copy, until the clipboard is cleared
    property string message: ""
    property bool failed: false
    property real clearsAt: 0    // ms since the epoch
    property int clearsIn: 0     // seconds left, counted down while the popover is open

    signal finished()   // a value was copied

    // a failure is only interesting to the popover it happened in
    function dismissFailure() {
        if (!root.failed) return;

        root.message = "";
        root.failed = false;
    }

    function countDown() {
        root.clearsIn = Math.max(0, Math.ceil((root.clearsAt - Date.now()) / 1000));
    }

    function refresh() {
        lister.running = true;
    }

    function copyPassword(entry) {
        root.start(entry, "password", ["pass", "show", entry.name]);
    }

    function copyUsername(entry) {
        root.start(entry, "username", ["pass", "show", entry.name]);
    }

    function start(entry, field, command) {
        if (pass.running) return;

        root.entry = entry;
        root.field = field;
        pass.command = command;
        pass.running = true;
    }

    function finish(output) {
        const lines = output.split("\n");

        // An entry that only holds a TOTP secret has no password; copy its current code instead.
        // The secret itself must never reach the clipboard.
        if (root.field === "password" && lines[0].startsWith("otpauth://")) {
            Qt.callLater(root.start, root.entry, "code", ["pass", "otp", root.entry.name]);
            return;
        }

        const value = root.field === "username" ? root.findUsername(lines) : lines[0];

        if (value === "") {
            root.fail(`${root.entry.label} has no ${root.field}`);
            return;
        }

        root.copied = value;
        clip.stdinEnabled = true;
        clip.running = true;
        clearTimer.restart();

        root.clearsAt = Date.now() + root.clipboardTtl;
        root.countDown();
        root.report(`Copied ${root.entry.label} ${root.field}`, false);
        root.finished();
    }

    // a `user:` / `username:` / `login:` / `email:` line below the password, else the account in an
    // otpauth://totp/Issuer:account?... URI
    function findUsername(lines) {
        for (const key of ["user(?:name)?", "login", "e-?mail"]) {
            const line = lines.slice(1).find(l => new RegExp(`^${key}\\s*:`, "i").test(l));
            if (line) return line.slice(line.indexOf(":") + 1).trim();
        }

        const uri = lines.find(l => l.startsWith("otpauth://"));
        const account = uri?.match(/^otpauth:\/\/[^/]+\/([^?]*)/)?.[1] ?? "";
        return decodeURIComponent(account).split(":").pop().trim();
    }

    function fail(message) {
        root.report(message, true);
    }

    function report(message, failed) {
        root.message = message;
        root.failed = failed;

        if (Popovers.current !== "vault")
            Quickshell.execDetached(["notify-send", "-u", failed ? "critical" : "normal", "-t", "3000", "Vault", message]);
    }

    // "work/github" is `github` in the `work` group; "personal/aws/prod" is `aws/prod` in `personal`
    function parse(name) {
        const slash = name.indexOf("/");

        return slash > 0
            ? { name, group: name.slice(0, slash), label: name.slice(slash + 1) }
            : { name, group: root.ungroupedName, label: name };
    }

    // Every *.gpg under the store, pruning dot dirs (.git, .extensions). -mindepth keeps the prune
    // off the store itself, which is a dot dir (~/.password-store).
    Process {
        id: lister
        running: true
        command: ["find", "-L", root.store, "-mindepth", "1", "-name", ".*", "-prune",
            "-o", "-type", "f", "-name", "*.gpg", "-printf", "%P\n"]

        stdout: StdioCollector {
            id: listerOut

            onStreamFinished: {
                const entries = listerOut.text.split("\n")
                    .filter(l => l !== "")
                    .map(l => root.parse(l.replace(/\.gpg$/, "")))
                    .filter(e => !root.hiddenGroups.includes(e.group))
                    .sort((a, b) => a.label.localeCompare(b.label));

                // keep the selection of an open popover when nothing changed
                if (JSON.stringify(entries) !== JSON.stringify(root.entries)) root.entries = entries;
            }
        }
    }

    Process {
        id: pass

        stdout: StdioCollector { id: passOut }
        stderr: StdioCollector { id: passErr }

        onExited: exitCode => {
            if (exitCode === 0) root.finish(passOut.text);
            else root.fail(passErr.text.trim().split("\n").pop() || `cannot read ${root.entry.name}`);
        }
    }

    // wl-copy reads the value from stdin, then forks to serve the selection
    Process {
        id: clip
        command: ["wl-copy"]
        stdinEnabled: true

        onStarted: {
            clip.write(root.copied);
            clip.stdinEnabled = false;
        }
    }

    Timer {
        id: clearTimer
        interval: root.clipboardTtl

        onTriggered: {
            clipCheck.running = true;
            if (!root.failed) root.message = "";
        }
    }

    Timer {
        interval: 1000
        running: clearTimer.running && Popovers.current === "vault"
        repeat: true
        triggeredOnStart: true
        onTriggered: root.countDown()
    }

    Process {
        id: clipCheck
        command: ["wl-paste", "-n"]

        stdout: StdioCollector {
            id: clipText

            onStreamFinished: {
                if (clipText.text === root.copied) Quickshell.execDetached(["wl-copy", "--clear"]);
                root.copied = "";
            }
        }
    }
}
