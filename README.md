# Screentone

An opinionated flavour of CachyOS: Hyprland, one colour, and dots everywhere.

> Unofficial. Not made, checked or supported by the CachyOS team. Please report problems here, not to them.

![Desktop](screenshots/desktop.png)

## The opinions

- **One look.** Charcoal and purple with one font family, from the start screen to the text editor. Pick another colour, a light theme, or let your wallpaper decide, and everything follows.
- **Dots.** Wallpaper, clock, sliders and the terminal globe are all screentones: more light, bigger dots.
- **Wide middle.** Your main window takes the centre half of the screen, the others go left and right.
- **Settings are an app, not a text file.** Super+, opens it: screens, sound, look, input, Bluetooth, network, default apps.
- **Changes to screens undo themselves** after 15 seconds unless you keep them.
- **Nothing warms, dims or locks the screen** unless you ask for it.
- **Updates can be undone.** Your own changes to the files stay, and one button brings the last version back.

![Settings](screenshots/settings.png)
![Terminal](screenshots/fastfetch.png)

## Handy things

| Keys | What |
|---|---|
| Print | Screenshot, copied and saved only if you want: drag an area or click a window, then draw, hide, pin, read the text, or record it as a video or GIF |
| Alt+Tab | Switch windows, with live pictures |
| Super+^ | A terminal that drops down from the top (the key left of 1) |
| Super+Ctrl+wheel | Magnifier |
| Super+Ctrl+1 to 9 | Open a saved layout: the same windows in the same places |
| Super+Tab | Every workspace with live windows. Drag a window to move it |
| Super | Apps, sums (`15% of 80`, `5 ft to cm`), timers (`timer 10 tea`) |
| Super+. | Emoji by name |
| Super+V | What you copied before |
| Super+Shift+T | Copy text or a QR code from the screen |
| Super+Shift+P | Pick a colour from the screen |
| Super+Shift+R | Record an area, or click a screen. Again to stop |
| Super+G | Game mode: no animations anywhere (windows, desktop, apps) and no pop-ups. Comes on by itself for fullscreen games |

Every screen has its own bar: right-click an empty spot on it to choose its side and drag its parts into order. Click the clock for a calendar and quick timers.

Also in it:

- **Phone.** Battery, messages, files and ringing it, through KDE Connect.
- **Echo.** Say something on it, set a reminder, pause or turn it down. Needs the separate echo-assistant server.
- **Notifications** grouped by app. Answer in place, or mute one app.
- **Widgets** for music, weather, timers and how busy the PC is. Off until you switch them on.
- **Four sets of sounds**, made by `sounds.py`, or your own files.
- **A welcome screen** after the first login, for language, keyboard, screens and colours.

## Install

On CachyOS or Arch, as your normal user:

    ./install.sh

Old settings are kept next to the new ones as `*.before-tay`. Then choose Hyprland on the login screen. `./login-boot.sh` adds the matching start and login screens; it asks for your password. Super+F1 lists the shortcuts.
`iso/build.sh` builds an installer image.

## What is where

| Folder | What |
|---|---|
| `quickshell/tay` | Bar, launcher, panels, settings app, wallpaper |
| `hypr` | Windows, shortcuts, lock screen |
| `claude` | Voice assistant. Needs your own Claude Code login |
| `boot` | The start screen |
| `iso` | The installer image |
| `website` | The web page |
| `fastfetch` | The ASCII globe |
| `nvim`, `kitty`, `fish`, `btop`, `gtk`, `sddm` | The same look for the rest |

## Licence

MIT, see `LICENSE`. The Maerz fonts in `fonts` are under the SIL Open Font License 1.1.
