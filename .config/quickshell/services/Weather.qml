pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// The OpenWeatherMap one-call response, fetched with curl every 15 min. A failed fetch keeps the
// last response, which is also cached under XDG_CACHE_HOME (the same file the old bar uses) so a
// restart starts from it. Needs OPENWEATHERMAP_LAT / _LON / _API_KEY in the environment.
Singleton {
    id: root

    readonly property string city: "Renton"   // one-call responses carry no place name
    readonly property int forecastHours: 12   // window for the high / low

    readonly property string lat: Quickshell.env("OPENWEATHERMAP_LAT") ?? ""
    readonly property string lon: Quickshell.env("OPENWEATHERMAP_LON") ?? ""
    readonly property string apiKey: Quickshell.env("OPENWEATHERMAP_API_KEY") ?? ""

    property var response: null
    readonly property var current: response?.current ?? null
    readonly property bool available: current !== null

    readonly property var hourly: (response?.hourly ?? []).slice(0, forecastHours).map(h => h.temp)
    readonly property string temperature: available ? degrees(current.temp) : "–"
    readonly property string high: hourly.length ? degrees(Math.max(...hourly)) : "–"
    readonly property string low: hourly.length ? degrees(Math.min(...hourly)) : "–"
    readonly property string humidity: available ? current.humidity + "%" : "–"
    readonly property string condition: current?.weather?.[0]?.main ?? "–"
    readonly property string sunHours: available ? `${clockTime(current.sunrise)}–${clockTime(current.sunset)}` : "–"

    // how far the sun is between sunrise (0) and sunset (1); outside of that at night, -1 when unknown
    readonly property real sunProgress: available
        ? (Time.now.getTime() / 1000 - current.sunrise) / (current.sunset - current.sunrise) : -1
    readonly property bool day: sunProgress >= 0 && sunProgress <= 1

    // the same between sunset (0) and the next sunrise (1), reusing today's times for the day before
    // and after; outside of that by day, or when the response is more than a day old
    readonly property real nightProgress: {
        if (!available) return -1;

        const now = Time.now.getTime() / 1000;
        const sunset = now < current.sunrise ? current.sunset - 86400 : current.sunset;
        const night = 86400 - (current.sunset - current.sunrise);

        return (now - sunset) / night;
    }
    readonly property bool night: nightProgress > 0 && nightProgress < 1

    // a StrokeIcon name; https://openweathermap.org/weather-conditions#Weather-Condition-Codes-2
    readonly property string icon: {
        const code = current?.weather?.[0]?.id ?? -1;

        if (code === 800) return day ? "sun" : "moon";
        if (code >= 801 && code <= 802) return day ? "cloud-sun" : "cloud-moon";
        if (code >= 600 && code <= 622) return "cloud-snow";
        if (code >= 300 && code <= 531) return "cloud-rain";
        if (code >= 200 && code <= 232) return "cloud-lightning";
        if (code === 781) return "wind";
        if (code >= 701 && code <= 771) return "cloud-fog";
        return "cloud";
    }

    function degrees(value) {
        return Math.round(value) + "°";
    }

    // "7:41"
    function clockTime(unix) {
        return Qt.formatTime(new Date(unix * 1000), "h:mm AP").split(" ")[0];
    }

    // -f keeps HTTP errors out of stdout
    Process {
        id: fetcher
        command: ["curl", "-sf", "https://api.openweathermap.org/data/3.0/onecall"
            + `?lat=${root.lat}&lon=${root.lon}&units=imperial&exclude=minutely&appid=${root.apiKey}`]

        stdout: StdioCollector { id: fetcherOut }

        onExited: exitCode => {
            if (exitCode !== 0) return;

            try {
                root.response = JSON.parse(fetcherOut.text);
                cache.setText(fetcherOut.text);
            } catch (e) {}
        }
    }

    FileView {
        id: cache
        path: (Quickshell.env("XDG_CACHE_HOME") ?? (Quickshell.env("HOME") + "/.cache")) + "/quickshell-weather.json"
        printErrors: false
        atomicWrites: true

        // only seed from the cache while nothing fresher has arrived
        onLoaded: {
            if (root.response !== null) return;

            try {
                root.response = JSON.parse(cache.text());
            } catch (e) {}
        }
    }

    Timer {
        interval: 900000
        running: root.lat !== "" && root.lon !== "" && root.apiKey !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: fetcher.running = true
    }
}
