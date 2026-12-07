import QtQuick
import qs

// An outline icon, 18px with stroke width 2 on a 24-unit grid. Drawn as an inline SVG so the color
// can follow the state. Most shapes are from Lucide (ISC license).
Image {
    id: root

    required property string name
    property color color: Theme.text
    property real size: 18
    property real strokeWidth: 2

    readonly property var shapes: ({
        // rail
        "key": '<circle cx="8" cy="16" r="4"/><path d="M10.8 13.2 20 4M17 7l3 3"/>',
        "sliders": '<circle cx="16" cy="7" r="2"/><circle cx="8" cy="17" r="2"/><path d="M3 7h11M18 7h3M3 17h3M10 17h11"/>',
        "inbox": '<path d="M21 13h-5l-2 3h-4l-2-3H3"/><path d="M6 5 3 13v6h18v-6l-3-8z"/>',
        "spotify": '<circle cx="12" cy="12" r="10"/><path d="M6.5 9q5.8-1.8 11 1M7.2 12.6q4.8-1.4 9 .9M8 16q3.8-1 7 .7"/>',

        // popovers
        "search": '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>',
        "volume": '<path d="M11 5 6 9H3v6h3l5 4z"/><path d="M15 9a4 4 0 0 1 0 6M18 6.5a8 8 0 0 1 0 11"/>',
        "volume-off": '<path d="M11 5 6 9H3v6h3l5 4z"/><path d="m16 9 5 6M21 9l-5 6"/>',
        "lock": '<rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/>',
        "logout": '<path d="M14 4h6v16h-6M15 12H4M8 8l-4 4 4 4"/>',
        "moon": '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5z"/>',
        "reboot": '<path d="M20 12a8 8 0 1 1-2.3-5.7L20 8.5"/><path d="M20 3.5v5h-5"/>',
        "power": '<path d="M12 3v9M18 6.5a8.5 8.5 0 1 1-12 0"/>',

        "previous": '<path d="M19 5v14L9 12zM5 5v14"/>',
        "play": '<path d="M7 4v16l13-8z"/>',
        "pause": '<path d="M8 5v14M16 5v14"/>',
        "next": '<path d="M5 5v14l10-7zM19 5v14"/>',

        // notifications
        "close": '<path d="M18 6 6 18M6 6l12 12"/>',

        // weather
        "sun": '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M6.3 17.7l-1.4 1.4M19.1 4.9l-1.4 1.4"/>',
        "cloud": '<path d="M17.5 19H9a7 7 0 1 1 6.71-9h1.79a4.5 4.5 0 1 1 0 9z"/>',
        "cloud-sun": '<path d="M12 2v2M4.9 4.9l1.4 1.4M20 12h2M19.1 4.9l-1.4 1.4M15.9 12.7a4 4 0 0 0-5.9-4.1"/><path d="M13 22H7a5 5 0 1 1 4.9-6H13a3 3 0 0 1 0 6z"/>',
        "cloud-moon": '<path d="M10.1 9A6 6 0 0 1 14 3a4.5 4.5 0 0 0 7 5.5 6 6 0 0 1-4 7"/><path d="M13 22H7a5 5 0 1 1 4.9-6H13a3 3 0 0 1 0 6z"/>',
        "cloud-fog": '<path d="M17.5 14a4 4 0 0 0 .6-7.9A6.5 6.5 0 0 0 5.7 7.6 3.3 3.3 0 0 0 6.5 14z"/><path d="M4 18h16M7 22h10"/>',
        "cloud-rain": '<path d="M17.5 14a4 4 0 0 0 .6-7.9A6.5 6.5 0 0 0 5.7 7.6 3.3 3.3 0 0 0 6.5 14z"/><path d="M8 18v3M12 18v4M16 18v3"/>',
        "cloud-snow": '<path d="M17.5 14a4 4 0 0 0 .6-7.9A6.5 6.5 0 0 0 5.7 7.6 3.3 3.3 0 0 0 6.5 14z"/><path d="M8 18h.01M8 22h.01M12 20h.01M16 18h.01M16 22h.01"/>',
        "cloud-lightning": '<path d="M17.5 14a4 4 0 0 0 .6-7.9A6.5 6.5 0 0 0 5.7 7.6 3.3 3.3 0 0 0 6.5 14"/><path d="m13 11-3 5h4l-3 5"/>',
        "wind": '<path d="M17.7 7.7A2.5 2.5 0 1 1 19.5 12H2M9.6 4.6A2 2 0 1 1 11 8H2M12.6 19.4A2 2 0 1 0 14 16H2"/>',
    })

    width: size
    height: size
    sourceSize: Qt.size(size, size)
    source: "data:image/svg+xml;utf8," + encodeURIComponent(
        `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="${color}"`
        + ` stroke-width="${strokeWidth}" stroke-linecap="round" stroke-linejoin="round">${shapes[name] ?? ""}</svg>`)
}
