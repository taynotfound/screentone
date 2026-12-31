<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/banner-light.svg">
    <img src="screenshots/banner-dark.svg" alt="Screentone" width="100%">
  </picture>
</h1>

<p align="center">
  My desktop on top of CachyOS. Hyprland, with its own bar, launcher, settings app, lock screen and login screen.<br>
  Most of it is drawn in dots, like the screentone sheets used in manga.
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;&nbsp; <a href="#keys">Keys</a> &nbsp;&nbsp; <a href="#what-is-where">Files</a> &nbsp;&nbsp; <a href="#made-with-ai">Made with AI</a>
</p>

![A short recording: the hills after login, the launcher, two windows, the quick panel, then other colours and the light theme](screenshots/film.webp)

> [!NOTE]
> Unofficial. Not made, checked or supported by the CachyOS team. Please report problems here, not to them.

## What it does

**Windows.** The main window takes the centre half of the screen, the others go left and right. Arrangements can be saved and opened again with one shortcut.

**Settings.** <kbd>Super</kbd> <kbd>,</kbd> opens an app for screens, sound, look, input, Bluetooth, network and updates, so there are no config files to edit. A change to a screen is undone after 15 seconds unless you keep it.

**Colours.** Light or dark and the accent are set in one place. The terminal, editor, apps and login screen follow.

**Bar.** Every screen has its own. Right-click an empty spot on it to choose its side and drag its parts into order. Click the clock for a calendar and timers.

**Quick panel.** <kbd>Super</kbd> <kbd>N</kbd> shows sound, music and notifications, which are grouped by app and can be answered there. It also shows your phone through KDE Connect, and an Echo if you run the separate echo-assistant server.

**Sounds.** Four sets, made by `sounds.py`, or your own files.

Widgets for music, weather, timers and system load are off until you turn them on. The screen is not dimmed, warmed or locked unless you ask for it. An update can be undone, and it keeps your own changes to the files.

| Dark | Light |
|:---:|:---:|
| ![The desktop in dark](screenshots/desktop.png) | ![The desktop in light](screenshots/light.png) |
| **Three windows** | **Settings** |
| ![Terminal, editor and git log side by side](screenshots/windows.png) | ![The Look page in Settings](screenshots/settings.png) |

## Install

On CachyOS or Arch, as your normal user:

```sh
git clone https://github.com/taynotfound/screentone
cd screentone
./install.sh
```

Then choose Hyprland on the login screen. Your old settings are kept next to the new ones as `*.before-tay`.

The script also installs the matching start and login screens. Run `./login-boot.sh` again after changing colours to update them.

To build an installer image for a whole PC, run `iso/build.sh`. That installer erases the disk you choose.

## Keys

| | |
|---|---|
| <kbd>Super</kbd> | Apps, sums (`15% of 80`, `5 ft to cm`) and timers (`timer 10 tea`) |
| <kbd>Super</kbd> <kbd>Tab</kbd> | Every workspace with live windows. Drag a window to move it |
| <kbd>Alt</kbd> <kbd>Tab</kbd> | Switch windows |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>1</kbd> to <kbd>9</kbd> | Open a saved layout |
| <kbd>Super</kbd> <kbd>G</kbd> | Game mode: no animations, no pop-ups. Comes on by itself for fullscreen games |
| <kbd>Print</kbd> | Screenshot: drag an area or click a window, then draw, hide, pin, read the text or record. It is copied, and saved only if you press Save |
| <kbd>Super</kbd> <kbd>F1</kbd> | All keys |

<details>
<summary>More keys</summary>

| | |
|---|---|
| <kbd>Super</kbd> <kbd>^</kbd> | A terminal that drops down from the top (the key left of 1) |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> + wheel | Magnifier |
| <kbd>Super</kbd> <kbd>V</kbd> | What you copied before |
| <kbd>Super</kbd> <kbd>.</kbd> | Emoji by name |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>T</kbd> | Copy text or a QR code from the screen |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>P</kbd> | Pick a colour from the screen |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>R</kbd> | Record an area, or click a screen. Again to stop |

</details>

## What is where

| Folder | What |
|---|---|
| [`quickshell/tay`](quickshell/tay) | Bar, launcher, panels, settings app, wallpaper |
| [`hypr`](hypr) | Windows, shortcuts, lock screen |
| [`claude`](claude) | Voice assistant. Needs your own Claude Code login |
| [`boot`](boot), [`sddm`](sddm) | Start screen and login screen |
| [`iso`](iso) | The installer image |
| [`website`](website) | The web page |
| [`fastfetch`](fastfetch) | The globe in the terminal |
| `nvim`, `kitty`, `fish`, `btop`, `gtk` | The same look for the rest |

## Made with AI

Most of the code was written with Claude, an AI by Anthropic. The ideas, the look and the decisions are Tay's. Expect some rough edges, and please open an issue when you find one.

## Licence

MIT, see [`LICENSE`](LICENSE). The Maerz fonts in [`fonts`](fonts) are under the SIL Open Font License 1.1.
