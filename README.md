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
  <a href="https://taynotfound.github.io/screentone/">Website</a> &nbsp;&nbsp; <a href="#install">Install</a> &nbsp;&nbsp; <a href="#keys">Keys</a> &nbsp;&nbsp; <a href="#files">Files</a> &nbsp;&nbsp; <a href="#made-with-ai">Made with AI</a>
</p>

![A short recording: the hills after login, the launcher, two windows, the quick panel, then other colours and the light theme](screenshots/film.webp)

> [!NOTE]
> Unofficial. Not made, checked or supported by the CachyOS team. Please report problems here, not to them.

<h2 id="what-it-does">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/what-it-does-light.svg">
    <img src="screenshots/what-it-does-dark.svg" alt="What it does" width="100%">
  </picture>
</h2>

**Windows.** The main window takes the centre half of the screen, the others go left and right. Arrangements can be saved and opened again with one shortcut.

**Settings.** <kbd>Super</kbd> <kbd>,</kbd> opens an app for screens, sound, look, input, Bluetooth, network and updates, so there are no config files to edit. A change to a screen is undone after 15 seconds unless you keep it.

**Colours.** Light or dark and the accent are set in one place. The terminal, editor, apps and login screen follow.

**Bar.** Every screen has its own. Right-click an empty spot on it to choose its side and drag its parts into order. Click the clock for a calendar and timers.

**Quick panel.** <kbd>Super</kbd> <kbd>N</kbd> shows sound, music and notifications, which are grouped by app and can be answered there. It also shows your phone through KDE Connect, and an Echo if you run the separate echo-assistant server.

**Sounds.** Four sets, made by `sounds.py`, or your own files.

**Dictation.** Hold <kbd>Super</kbd> <kbd>D</kbd> and speak, and the words are typed into the window in use. It understands 25 European languages and runs on your PC. The speech model is a 620 MB download in Settings.

**Games.** <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>G</kbd> shows what Steam and Heroic have installed, on all drives, with a switch for an FPS display.

**Focus.** For 25 minutes nothing pops up and the apps you chose are out of sight. A message at the end says what waited.

**Undo.** Every update makes a snapshot first, and Settings can go back to one. This needs btrfs and Snapper, as the installer image sets them up.

**Easier to use.** Bigger text and pointer, strong contrast, colours shifted for colour-blind eyes, a flash for new notifications and a screen reader.

**A new PC.** Settings saves your apps, settings, fonts and pictures to one file, and the installer brings them back from a stick. Passwords, logins and browser data are not in it.

Widgets for music, weather, timers and system load are off until you turn them on. The screen is not dimmed, warmed or locked unless you ask for it. An update can be undone, and it keeps your own changes to the files.

| Dark | Light |
|:---:|:---:|
| ![The desktop in dark](screenshots/desktop.png) | ![The desktop in light](screenshots/light.png) |
| **Three windows** | **Settings** |
| ![Terminal, editor and git log side by side](screenshots/windows.png) | ![The Look page in Settings](screenshots/settings.png) |

<h2 id="install">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/install-light.svg">
    <img src="screenshots/install-dark.svg" alt="Install" width="100%">
  </picture>
</h2>

On CachyOS or Arch, as your normal user:

```sh
git clone https://github.com/taynotfound/screentone
cd screentone
./install.sh
```

Then choose Hyprland on the login screen. Your old settings are kept next to the new ones as `*.before-tay`.

The script also installs the matching start and login screens. Run `./login-boot.sh` again after changing colours to update them.

For an empty PC there is an [installer image](https://github.com/taynotfound/screentone/releases/latest) that brings CachyOS along. It erases the disk you choose. GitHub builds a fresh one every month; `iso/build.sh` builds it on your own PC.

<h2 id="keys">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/keys-light.svg">
    <img src="screenshots/keys-dark.svg" alt="Keys" width="100%">
  </picture>
</h2>

| | |
|---|---|
| <kbd>Super</kbd> | Apps, sums (`15% of 80`, `5 ft to cm`) and timers (`timer 10 tea`) |
| <kbd>Super</kbd> <kbd>Tab</kbd> | Every workspace with live windows. Drag a window to move it |
| <kbd>Alt</kbd> <kbd>Tab</kbd> | Switch windows |
| <kbd>Super</kbd> <kbd>Ctrl</kbd> <kbd>1</kbd> to <kbd>9</kbd> | Open a saved layout |
| <kbd>Super</kbd> <kbd>G</kbd> | Game mode: no animations, no pop-ups. Comes on by itself for fullscreen games |
| <kbd>Super</kbd> <kbd>D</kbd>, held | Dictation. Tap it instead, and a pause ends it |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>G</kbd> | Games |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>F</kbd> | Focus |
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

<h2 id="memory">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/memory-light.svg">
    <img src="screenshots/memory-dark.svg" alt="Memory" width="100%">
  </picture>
</h2>

Measured on a virtual PC right after installing from the image, about a minute after logging in:

| | PC with 8 GB | PC with 2 GB |
|---|---|---|
| Nothing open | 1.0 GB | 0.8 GB |
| A terminal and Firefox with an empty tab | 1.7 GB | 1.3 GB |

That is everything together, Linux included. The bar, launcher, settings and wallpaper are one program that takes 180 to 200 MB with a graphics card, and more without one. Opening and closing its windows 72 times did not make it grow further.

<h2 id="files">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/files-light.svg">
    <img src="screenshots/files-dark.svg" alt="Files" width="100%">
  </picture>
</h2>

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

<h2 id="made-with-ai">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/made-with-ai-light.svg">
    <img src="screenshots/made-with-ai-dark.svg" alt="Made with AI" width="100%">
  </picture>
</h2>

Most of the code was written with Claude, an AI by Anthropic. The ideas, the look and the decisions are Tay's. Expect some rough edges, and please open an issue when you find one.

<h2 id="licence">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="screenshots/licence-light.svg">
    <img src="screenshots/licence-dark.svg" alt="Licence" width="100%">
  </picture>
</h2>

MIT, see [`LICENSE`](LICENSE). The Maerz fonts in [`fonts`](fonts) are under the SIL Open Font License 1.1.
