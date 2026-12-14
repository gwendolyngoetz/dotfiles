# quickshell

Quickshell (0.3.1) rail, sidecar, app launcher and notification daemon for sway. `launch.sh` restarts it (`qs kill`, then
`qs --daemonize`); `qs log` reads the daemon's log.

## Layout

| file | role |
| --- | --- |
| `shell.qml` | the `Rail`s and `Sidecar`, the `Launcher`, the `Notifications` daemon |
| `Config.qml` | output names, workspaces per output |
| `Theme.qml` | design tokens of the rail, popovers, sidecar, launcher and notifications |
| `services/` | singletons behind them: time, workspaces, system stats, weather, air quality, vault, audio, Spotify, the open popover |
| `widgets/` | shared pieces: text styles, stroke icons, buttons, panels, app icons or letters, stat tiles, the Spotify player |
| `rail/` | the rail on `Config.leftOutput` and its Vault, Volume, Controls, Tray and Spotify popovers; the one on `Config.rightOutput` has only the clock and workspaces. Each rail lists its own output's workspaces, or both when the other rail is missing |
| `sidecar/` | the sidecar on `Config.rightOutput`: cards over a drawn landscape (`*.svg`) |
| `launcher/` | the app launcher: search field, three cards, list |
| `notifications/Notifications.qml` | the notification daemon: `NotificationServer`, the stack of cards, "Clear all" |
| `notifications/NotificationConfig.qml` | placement, timeouts, snooze time, per-app rules |
| `notifications/NotificationEntry.qml` | state of one notification: age, time left, snooze |
| `notifications/NotificationCard.qml` | one card: app letters, text, buttons, countdown ring, progress line, clicks |

## Rail and sidecar

- **Workspaces** – focus comes from `Quickshell.I3`, the tiling from `swaymsg -t get_tree`, re-read on
  `window` and `workspace` events. Sway sends no event for a resize or a layout change, so those
  show up with the next event (a focus change is enough). Clicks run `workspace number "N:N"`,
  matching the names in the sway config. A window that wants attention turns its workspace pink on
  the rail and the sidecar until that workspace gets the focus. Workspace 10 is Spotify's: the rail
  shows it only while Spotify is open, playing or paused (from Mpris), as an icon; the sidecar always
  has its light.
- **Popovers** – opened from the left monitor's rail; Vault and Controls also with `qs ipc call vault toggle` and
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
- **Spotify** – right click on its workspace icon on the left monitor's rail opens the player: cover, track, previous / play /
  next, and a progress bar to click or drag. It closes when Spotify does. The sidecar has the same
  player in a card below the system stats while a song is playing or paused.
- **Sun and moon** – the sun crosses the arc from sunrise to sunset, the moon from sunset to sunrise
  (not its real rise and set, so its phase shows every night). The phase is calculated from the date.
- **Tray** – left click activates an item, middle click is secondary activate, right click opens its menu
  (left click too for menu-only items). Native menus require `//@ pragma UseQApplication` in `shell.qml`;
  changing this startup pragma requires a full restart with `launch.sh`, not just a QML reload.
- **Weather and air quality** – OpenWeatherMap and AirNow with `curl` every 15 min. A failed fetch keeps the
  last reading; the weather is also cached in `$XDG_CACHE_HOME/quickshell-weather.json` for restarts.
- **Stats** – CPU, memory and temperature every 5s, disk every minute.
- **Fonts** – Inter, Space Grotesk and JetBrains Mono Nerd Font, all in `~/.local/share/fonts`.

## Launcher

`qs ipc call launcher toggle` (`Ctrl+e` or `$mod+d`) shows/hides it (`show` and `hide` also exist). It is
a normal window titled `launcher`, which sway floats and strips the border from via a `for_window` rule
matching `app_id="quickshell"` (native Wayland windows have no `class`; check the actual value
with `swaymsg -t get_tree` if the rule does not match). The window is 48px larger than the launcher on
every side, for the shadow.

- **Matching** – every whitespace-separated token of the query must match the name, generic name,
  comment, categories or keywords of an entry. Exact names come first, then names starting with the
  query, names containing it and the rest, each sorted by name. The first three are the cards.
- **Duplicate shortcuts** – entries with the same name, command, working directory and terminal setting
  share one result. Keywords from either shortcut still work.
- **Icons** – from the desktop entry: the icon theme or a file. Without one, two letters of the name on a
  colored tile.
- **Keys** – the arrows move between the cards and the list; Tab / Ctrl-n / Ctrl-p / PgUp / PgDn /
  Ctrl-Home / Ctrl-End go through both in order. Enter opens, Escape closes, and so does losing focus.

## Notifications

Quickshell needs exclusive access to the D-Bus name `org.freedesktop.Notifications`.

- **Placement** – a layer-shell overlay on `Config.leftOutput` (first screen when absent), 16px from the
  top-right corner. Critical ones are on top, then the newest.
- **Grouping** – notifications of one app and urgency share a card, which shows the newest and
  "+N earlier". Closing it brings up the one before. Critical ones always get their own card.
- **Timeouts** – low / normal expire after 10s, critical never, a client's own timeout wins. The ring
  around the × is the time left; without a timeout there is none. Time only runs while a notification
  is on screen, not while it waits behind a newer one.
- **Progress** – the `value` hint, in percent, is a line along the bottom.
- **Clicks** – left click or × dismisses, middle click fires the `default` action (or the only one) and
  dismisses, right click or "Clear all" dismisses all but the snoozed ones.
- **Critical** – "Open" fires the same action as a middle click and is missing when there is none.
  "Snooze 10m" hides the card for that long; a reload brings it back early.
- **App letters** – no icons or images; the initials of the app name, on a color from the rules in
  `NotificationConfig.qml` or picked by the name. The rules also hide `Solaar`.

## Conventions

- Detected values (`ETHERNET_INT`, `TEMPERATURE_PATH`) live in the file that uses them:
  the environment variable wins, otherwise a one-shot `Process` detects it, otherwise the
  value shows as missing.
- Files with delegates set `pragma ComponentBehavior: Bound` and give `modelData` its real type
  (`ShellScreen`, `I3Workspace`, `SystemTrayItem`, `DesktopEntry`).
- JS-array models go through `ScriptModel`, so delegates are diffed rather than rebuilt.
- Icons are inline SVG shapes in `widgets/StrokeIcon.qml`.
- Components size themselves with `implicitWidth` / `implicitHeight`; parents may override.

## Things to check on first run

- Quickshell logs: `qs log` (or run `qs` in a terminal).
- Weather needs `OPENWEATHERMAP_*` and AirQuality `AIRNOW_API_*` in the environment (both
  come from `~/.private-env` via `.profile`).
- The vault needs `pass-otp` and `wl-clipboard`; its `notify-send` calls land in the notification daemon here.
- If `qs log` reports that Quickshell cannot claim the notification D-Bus name, stop any other
  notification daemon and restart Quickshell.
