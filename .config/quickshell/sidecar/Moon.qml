import QtQuick
import qs
import qs.services

// The moon in its current phase, as seen from the northern hemisphere: lit on the right while
// waxing, on the left while waning. The phase is calculated from the date, without the network.
Image {
    id: root

    readonly property real radius: 15

    // Angle between moon and sun in whole degrees: 0 new, 90 first quarter, 180 full, 270 last
    // quarter. Rounded, so the drawing only changes every two hours.
    readonly property int elongation: elongationAt(Time.now)
    readonly property bool waning: elongation > 180
    readonly property real cosine: Math.cos(elongation * Math.PI / 180)
    readonly property real illuminated: (1 - cosine) / 2

    // the sunlit half of the edge, then back along the terminator, which is half an ellipse
    readonly property string litPath: `M0 ${-radius}A${radius} ${radius} 0 0 1 0 ${radius}`
        + `A${(radius * Math.abs(cosine)).toFixed(2)} ${radius} 0 0 ${cosine > 0 ? 0 : 1} 0 ${-radius}z`

    // Meeus, Astronomical Algorithms, chapter 48: the mean elongation plus its largest corrections
    function elongationAt(date) {
        const rad = Math.PI / 180;
        const t = (date.getTime() / 86400000 + 2440587.5 - 2451545) / 36525;   // centuries since 2000
        const mean = 297.8501921 + 445267.1114034 * t;
        const d = mean * rad;
        const sun = (357.5291092 + 35999.0502909 * t) * rad;
        const moon = (134.9633964 + 477198.8675055 * t) * rad;

        const angle = mean + 6.289 * Math.sin(moon) - 2.1 * Math.sin(sun) + 1.274 * Math.sin(2 * d - moon)
            + 0.658 * Math.sin(2 * d) + 0.214 * Math.sin(2 * moon) + 0.11 * Math.sin(d);

        return Math.round((angle % 360 + 360) % 360) % 360;
    }

    width: 180
    height: 180
    sourceSize: Qt.size(width * Theme.landscapeScale, height * Theme.landscapeScale)

    // a glow as strong as the moon is full, the dark disc, and the lit part on top
    source: "data:image/svg+xml;utf8," + encodeURIComponent(
        `<svg xmlns="http://www.w3.org/2000/svg" viewBox="-90 -90 180 180">`
        + `<defs><radialGradient id="g" gradientUnits="userSpaceOnUse" cx="0" cy="0" r="90">`
        + `<stop offset="0" stop-color="#B9BCE0" stop-opacity="${(0.35 * illuminated).toFixed(3)}"/>`
        + `<stop offset="1" stop-color="#B9BCE0" stop-opacity="0"/></radialGradient></defs>`
        + `<circle r="90" fill="url(#g)"/>`
        + `<circle r="${radius}" fill="#34344A"/>`
        + `<path d="${litPath}" fill="#DEDDEC"${waning ? ' transform="scale(-1 1)"' : ""}/></svg>`)
}
