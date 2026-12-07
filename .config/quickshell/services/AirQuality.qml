pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// PM2.5 AQI from the AirNow API with curl every 15 min; -1 while unknown. A failed fetch keeps the
// last reading. Needs AIRNOW_API_ZIPCODE / AIRNOW_API_KEY in the environment.
Singleton {
    id: root

    readonly property string zipcode: Quickshell.env("AIRNOW_API_ZIPCODE") ?? ""
    readonly property string apiKey: Quickshell.env("AIRNOW_API_KEY") ?? ""

    property int aqi: -1
    readonly property bool good: aqi >= 0 && aqi <= 50

    // the EPA's categories; "Sensitive" is short for "Unhealthy for Sensitive Groups"
    readonly property string category: aqi < 0 ? ""
        : good ? "Good"
        : aqi <= 100 ? "Moderate"
        : aqi <= 150 ? "Sensitive"
        : aqi <= 200 ? "Unhealthy"
        : aqi <= 300 ? "Very unhealthy"
        : "Hazardous"

    Process {
        id: fetcher
        command: ["curl", "-sfL", "https://www.airnowapi.org/aq/observation/current/ziplatlong/"
            + `?format=application/json&zipCode=${root.zipcode}&API_KEY=${root.apiKey}`]

        stdout: StdioCollector { id: fetcherOut }

        onExited: exitCode => {
            if (exitCode !== 0) return;

            try {
                const pm = JSON.parse(fetcherOut.text).find(o => o.parameterName === "PM2.5");
                root.aqi = pm?.nowcastAQI ?? pm?.aqi ?? root.aqi;
            } catch (e) {}
        }
    }

    Timer {
        interval: 900000
        running: root.zipcode !== "" && root.apiKey !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: fetcher.running = true
    }
}
