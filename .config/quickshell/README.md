# quickshell

Quickshell (0.3.1) rail, sidecar, app launcher and notification daemon for sway. `launch.sh` restarts it (`qs kill`, then
`qs --daemonize`); `qs log` reads the daemon's log.

## Layout

| file | role |
| --- | --- |
| `shell.qml` | the `Rail` and `Sidecar` (or the old bars), the `Launcher`, the `Notifications` daemon |
| `Config.qml` | output names, workspaces per output, the `oldBar` switch; then the old bar's geometry, fonts, spacing |
| `Theme.qml` | design tokens of the rail, popovers, sidecar, launcher and notifications |
| `services/` | singletons behind them: time, workspaces, system stats, weather, air quality, vault, audio, Spotify, the open popover |
| `widgets/` | shared pieces: text styles, stroke icons, buttons, panels, app icons or letters, stat tiles, the Spotify player |
| `rail/` | the rail on `Config.leftOutput` and its Vault, Volume, Controls, Tray and Spotify popovers |
| `sidecar/` | the sidecar on `Config.rightOutput`: cards over a drawn landscape (`*.svg`) |
| `Colors.qml` | the old bar's palette; the base16 Dracula scheme as constants, with the bar colors derived from it |
| `bar/Bar.qml` | top bar: workspaces and spotify left, date and time centered, system modules right |
| `bar/Module.qml` | one bar module: padding, prefix icon, background, underline, highlight while its panel is open, click / scroll signals; hidden when `active` is false |
| `bar/InkIcon.qml` | an icon as wide as its visible glyph, so the gaps between modules look equal |
| `bar/OtpPanel.qml` | slide-down panel over the password store: generates, shows and copies OTP codes |
| `bar/ShutdownPanel.qml` | slide-down panel with the session actions: logout, sleep, reboot, shutdown |
| `bar/TrayPanel.qml` | slide-down panel listing the system tray items |
| `bar/WeatherPanel.qml` | slide-down info panel: read-only icon / label / value detail rows |
| `bar/SpotifyPanel.qml` | slide-down player panel: album art, track info, progress bar, prev / play-pause / next |
| `bar/modules/*.qml` | the modules |
| `launcher/` | the app launcher: search field, three cards, list |
| `notifications/Notifications.qml` | the notification daemon: `NotificationServer`, the stack of cards, "Clear all" |
| `notifications/NotificationConfig.qml` | placement, timeouts, snooze time, per-app rules |
| `notifications/NotificationEntry.qml` | state of one notification: age, time left, snooze |
| `notifications/NotificationCard.qml` | one card: app letters, text, buttons, line along the bottom, clicks |

## Rail and sidecar

- **Workspaces** – focus comes from `Quickshell.I3`, the tiling from `swaymsg -t get_tree`, re-read on
  `window` and `workspace` events. Sway sends no event for a resize or a layout change, so those
  show up with the next event (a focus change is enough). Clicks run `workspace number "N:N"`,
  matching the names in the sway config. A window that wants attention turns its workspace pink on
  the rail and the sidecar until that workspace gets the focus. Workspace 10 is Spotify's: the rail
  shows it only while Spotify is open, playing or paused (from Mpris), as an icon; the sidecar always
  has its light.
- **Popovers** – opened from the rail; Vault and Controls also with `qs ipc call vault toggle` and
  `qs ipc call controls toggle`.
  Escape, a click outside and switching workspace close them.
- **Vault** – the password store, one tab per folder; typing searches all of them. Enter copies the
  first line of the entry, or the current `pass otp` code when that line is an `otpauth://` URI.
  Shift+Enter copies the `user:` / `username:` / `login:` / `email:` line, else the account in the
  URI. The clipboard is cleared after 45s if it still holds the value.
  The popover shows the result and closes 2s after a copy, unless it is used again before that. It
  lets go of the keyboard while `pass` runs, so pinentry can ask for the passphrase.
- **Volume** – mute button and slider for the default Pipewire sink; click, drag or scroll the slider.
  The rail icon is crossed out while muted; scrolling on it changes the volume by 5%, which also unmutes,
  and right click opens `pavucontrol -t 4`.
- **Controls** – wired IPv4 address, stats, power actions.
  Lock runs `swaylock`.
- **Spotify** – right click on its workspace icon opens the player: cover, track, previous / play /
  next, and a progress bar to click or drag. It closes when Spotify does. The sidecar has the same
  player in a card below the system stats while a song is playing or paused.
- **Sun and moon** – the sun crosses the arc from sunrise to sunset, the moon from sunset to sunrise
  (not its real rise and set, so its phase shows every night). The phase is calculated from the date.
- **Stats** – CPU, memory and temperature every 5s, disk every minute.
- **Fonts** – Inter, Space Grotesk and JetBrains Mono Nerd Font, all in `~/.local/share/fonts`.

## Old bar

Set `oldBar` to `true` in `Config.qml` for the top bar on every monitor instead. It lives in `bar/` and
shares nothing with the rail but the weather cache file. The vault and controls IPC calls do nothing then.

### Modules

- **Workspaces** – `Quickshell.I3` (which speaks sway's i3-compatible IPC), this output's
  workspaces sorted by number, click to focus. The focused one is filled, one that is visible
  on an unfocused output is underlined. The binding-mode label comes from
  `swaymsg -t subscribe`, resubscribed when sway restarts.
- **Spotify** – `Quickshell.Services.Mpris`; `title - artist` cut to 30 characters. Left click
  slides `SpotifyPanel` down from the bar: album art spanning
  the panel height (the spotify glyph until it loads),
  title / artist / album, elapsed / total around a read-only progress bar, and
  prev / play-pause / next buttons, disabled when the player refuses the action. Right click jumps to workspace 10.
- **DateModule / TimeModule** – `SystemClock` ticking on the minute boundary.
- **Cpu / Memory / Temperature** – `FileView` on `/proc/stat`, `/proc/meminfo` and the hwmon
  file, reloaded every 2s without forking. Temperature reads `TEMPERATURE_PATH`; when unset it
  scans `/sys/class/hwmon/*/temp*_label` once for `Tdie` / `Package id` (falling back to `Tctl`)
  and hides when nothing is found.
- **Filesystem / Eth** – shell out to `df` and `ip` on their intervals. Eth uses `ETHERNET_INT`,
  else the first `e*` interface that is up.
- **Weather** – fetches the OpenWeatherMap one-call response with `curl` every 15 min, straight
  into memory; a failed fetch keeps the last response, and the last good one is cached in
  `$XDG_CACHE_HOME/quickshell-weather.json` so a restart starts from it (needs
  `OPENWEATHERMAP_*` in the environment, otherwise the module hides). The label shows the
  condition icon and temp; left click slides `WeatherPanel` down from the bar: city, conditions,
  temp / high / low over the next 12h, humidity, time of the reading, sunrise, sunset.
- **AirQuality** – PM2.5 AQI with the category initial ("42-G") from the AirNow API with `curl`
  every 15 min (needs `AIRNOW_API_*` in the environment, otherwise the module hides).
- **Volume** – `Quickshell.Services.Pipewire` default sink. Icon only; click toggles mute, scroll
  changes volume by 5%, right click opens `pavucontrol -t 4`.
- **Otp** – left click slides `OtpPanel` down from the bar: the `*.gpg` entries of
  `PASSWORD_STORE_DIR` (else `~/.password-store`) via `find`, grouped into tabs by pass's
  folder layout (`work/github` is `github` on the `work` tab; top-level entries go on the
  `other` tab). Picking one runs
  `pass otp <name>`, pipes the code into `wl-copy` and shows it beside the entry with a bar draining
  over the 30s TOTP period; the code is regenerated when the period rolls over. 45s after a copy
  the clipboard is cleared if it still holds the code. Right click copies the default account
  (`tools/github`) without opening the panel and reports through `notify-send`. Needs `pass-otp` and
  `wl-clipboard`.
- **ShutdownMenu** – left click slides `ShutdownPanel` down from the bar: logout (`swaymsg exit`) /
  sleep / reboot / poweroff; picking one runs its command. All but sleep need a second click on
  the row within 3s.
- **Tray** – left click slides `TrayPanel` down from the bar: the `Quickshell.Services.SystemTray`
  items with icon and name; the module hides while there are none. Left click activates an item,
  right click opens its menu below the bar, middle click is secondary activate. Menu-only items open
  their menu on left click too. Native tray menus require `//@ pragma UseQApplication` in
  `shell.qml`; adding or changing this startup pragma requires a full restart with `launch.sh`,
  not just a QML reload.

## Launcher

`qs ipc call launcher toggle` (`Ctrl+e` or `$mod+d`) shows/hides it (`show` and `hide` also exist). It is
a normal window titled `launcher`, which sway floats and strips the border from via a `for_window` rule
matching `app_id="quickshell"` (native Wayland windows have no `class`; check the actual value
with `swaymsg -t get_tree` if the rule does not match). The window is 48px larger than the launcher on
every side, for the shadow.

- **Matching** – every whitespace-separated token of the query must match the name, generic name,
  comment, categories or keywords of an entry. Exact names come first, then names starting with the
  query, names containing it and the rest, each sorted by name. The first three are the cards.
- **Icons** – from the desktop entry: the icon theme or a file. Without one, two letters of the name on a
  colored tile.
- **Keys** – the arrows move between the cards and the list; Tab / Ctrl-n / Ctrl-p / PgUp / PgDn /
  Ctrl-Home / Ctrl-End go through both in order. Enter opens, Escape closes, and so does losing focus.

## Notifications

Only one process can own `org.freedesktop.Notifications`, so dunst must not be started alongside it
(sway's `start-dunst.sh`).

- **Placement** – a layer-shell overlay on `Config.leftOutput` (first screen when absent), 16px from the
  top-right corner. Critical ones are on top, then the newest.
- **Grouping** – notifications of one app and urgency share a card, which shows the newest and
  "+N earlier". Closing it brings up the one before. Critical ones always get their own card.
- **Timeouts** – low / normal expire after 10s, critical never, a client's own timeout wins. The line along
  the bottom is the time left, or the `value` hint when there is one. Time only runs while a
  notification is on screen, not while it waits behind a newer one.
- **Clicks** – left click or × dismisses, middle click fires the `default` action (or the only one) and
  dismisses, right click or "Clear all" dismisses all but the snoozed ones.
- **Critical** – "Open" fires the same action as a middle click and is missing when there is none.
  "Snooze 10m" hides the card for that long; a reload brings it back early.
- **App letters** – no icons or images; the initials of the app name, on a color from the rules in
  `NotificationConfig.qml` or picked by the name. The rules also hide `Solaar`.

## Conventions

- Detected values (`ETHERNET_INT`, `TEMPERATURE_PATH`) live in the file that uses them:
  the environment variable wins, otherwise a one-shot `Process` detects it, otherwise the
  module hides / falls back.

- Files with delegates set `pragma ComponentBehavior: Bound` and give `modelData` its real type
  (`ShellScreen`, `I3Workspace`, `SystemTrayItem`, `DesktopEntry`).
- JS-array models go through `ScriptModel`, so delegates are diffed rather than rebuilt.
- Icons are Font Awesome 5 Free / Brands glyphs written as `\uXXXX` escapes; `Module` puts
  the gap between a prefix and the text.
- Components size themselves with `implicitWidth` / `implicitHeight`; parents may override.

## Things to check on first run

- Quickshell logs: `qs log` (or run `qs` in a terminal).
- Old bar fonts: `Config.fontFamily` is `Noto Sans`; icons need Font Awesome 5 Free and Brands.
- Weather needs `OPENWEATHERMAP_*` and AirQuality `AIRNOW_API_*` in the environment (both
  come from `~/.private-env` via `.profile`).
- Otp needs `pass-otp` and `wl-clipboard`; its `notify-send` calls land in the notification daemon here.
- Notifications: stop dunst first (`start-dunst.sh` in the sway config), or the server cannot
  claim the D-Bus name; `qs log` shows the failure.
