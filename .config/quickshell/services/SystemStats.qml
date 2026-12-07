pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// CPU, memory, disk and CPU temperature; -1 while a value is unknown.
// CPU, memory and temperature are read in-process every 5s, the disk with `df` every minute.
// TEMPERATURE_PATH in the environment names the sensor; otherwise the hwmon tree is scanned once
// by label, "Tdie" (AMD) or "Package id N" (Intel) first and "Tctl" as a fallback.
Singleton {
    id: root

    property int cpu: -1
    property int memory: -1
    property int disk: -1
    property int temperature: -1   // °C

    property string sensorPath: Quickshell.env("TEMPERATURE_PATH") ?? ""
    property real lastIdle: -1
    property real lastTotal: -1

    function percent(value) {
        return value < 0 ? "–" : value + "%";
    }

    function degrees(value) {
        return value < 0 ? "–" : value + "°";
    }

    function sampleCpu(contents) {
        // the guest fields at the end are already part of user and nice
        const fields = contents.split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
        if (fields.length < 5) return;

        const idle = fields[3] + fields[4];
        const total = fields.reduce((a, b) => a + b, 0);

        if (root.lastTotal >= 0 && total > root.lastTotal)
            root.cpu = Math.max(0, Math.round(100 * (1 - (idle - root.lastIdle) / (total - root.lastTotal))));

        root.lastIdle = idle;
        root.lastTotal = total;
    }

    function sampleMemory(contents) {
        const total = Number(contents.match(/MemTotal:\s+(\d+)/)?.[1] ?? 0);
        const available = Number(contents.match(/MemAvailable:\s+(\d+)/)?.[1] ?? 0);

        if (total > 0) root.memory = Math.round((total - available) * 100 / total);
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: root.sampleCpu(stat.text())
    }

    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: root.sampleMemory(meminfo.text())
    }

    FileView {
        id: sensor
        path: root.sensorPath
        printErrors: false

        onLoaded: {
            const value = parseInt(sensor.text());
            root.temperature = isNaN(value) ? -1 : Math.floor(value / 1000);
        }

        onLoadFailed: root.temperature = -1
    }

    Timer {
        interval: 5000
        running: true
        repeat: true

        onTriggered: {
            stat.reload();
            meminfo.reload();
            if (root.sensorPath !== "") sensor.reload();
        }
    }

    Process {
        running: root.sensorPath === ""
        command: ["bash", "-c", `
            best=""; fallback=""
            for l in /sys/class/hwmon/hwmon*/temp*_label; do
                case "$(cat "$l" 2>/dev/null)" in
                    Tdie|"Package id "*) best="\${l%_label}_input"; break ;;
                    Tctl)                fallback="\${l%_label}_input" ;;
                esac
            done
            echo "\${best:-$fallback}"
        `]

        stdout: StdioCollector {
            id: detected
            onStreamFinished: root.sensorPath = detected.text.trim()
        }
    }

    Process {
        id: df
        command: ["bash", "-c", `df -P -B1 / | awk 'NR==2 {printf "%d", $3*100/($3+$4) + 0.5}'`]

        stdout: StdioCollector {
            id: dfOut

            onStreamFinished: {
                const value = parseInt(dfOut.text);
                root.disk = isNaN(value) ? -1 : value;
            }
        }
    }

    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: df.running = true
    }
}
