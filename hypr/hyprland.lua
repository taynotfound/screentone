-- tay's desktop. Look values come from the shell's settings file, so the Look panel controls both.
local home = os.getenv("HOME")
local look = ""
local f = io.open(home .. "/.config/tay-shell/settings.json")
if f then look = f:read("a"); f:close() end
local function num(k, d) return tonumber(look:match('"' .. k .. '"%s*:%s*(-?[%d%.]+)')) or d end
local function bool(k, d) local v = look:match('"' .. k .. '"%s*:%s*(%a+)'); if v == nil then return d end; return v == "true" end
-- The colours the shell worked out: light, dark or from the wallpaper.
local theme = ""
f = io.open(home .. "/.config/tay-shell/theme.json")
if f then theme = f:read("a"); f:close() end
local function hue(k, d) return theme:match('"' .. k .. '"%s*:%s*"#(%x%x%x%x%x%x)"') or d end

-- Screens. Every monitor starts at its best mode; Settings, Screens does the rest.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- What Settings, Screens saved. It overrides the lines above.
pcall(dofile, home .. "/.config/tay-shell/monitors.lua")
local main = look:match('"mainScreen"%s*:%s*"([%w%-_]+)"')
if main then
  hl.workspace_rule({ workspace = "1", monitor = main, default = true })
  hl.config({ cursor = { default_monitor = main } })
end

hl.env("XCURSOR_SIZE", string.format("%d", num("pointer", 24)))
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user start hyprpolkitagent")
  hl.exec_cmd("qs -c tay")
  hl.exec_cmd("wl-paste --watch cliphist store")
  hl.exec_cmd("command -v kdeconnectd >/dev/null && kdeconnectd")   -- the phone
end)

local gap = num("gap", 4)
local filter = look:match('"filter"%s*:%s*"(%a+)"')   -- colours for colour-blind eyes
if filter == "none" then filter = nil end
hl.config({
  general = {
    gaps_in = gap / 2, gaps_out = gap, border_size = num("border", 2), layout = "master",
    col = { active_border = "rgb(" .. hue("accent", "a978ff") .. ")", inactive_border = "rgb(" .. hue("line", "2c2c30") .. ")" },
    resize_on_border = true,
  },
  -- Main window in the middle, 25 / 50 / 25 like the old KDE tiling.
  master = { orientation = "center", mfact = 0.5, new_status = "slave" },
  decoration = {
    rounding = num("radius", 10), rounding_power = 2,
    shadow = { enabled = false }, blur = { enabled = false },
    screen_shader = filter and home .. "/.config/quickshell/tay/filters/" .. filter .. ".frag" or "",
  },
  animations = { enabled = bool("motion", true) },
  input = {
    kb_layout = look:match('"kbLayout"%s*:%s*"(%a+)"') or "de", repeat_delay = num("keyDelay", 600), repeat_rate = num("keyRate", 25),
    numlock_by_default = bool("numlock", false), sensitivity = num("mouseSpeed", 0), accel_profile = bool("mouseFlat", false) and "flat" or "adaptive",
    natural_scroll = bool("scrollFlip", false), follow_mouse = bool("focusFollows", true) and 1 or 2, float_switch_override_focus = 0,
  },
  misc = { allow_session_lock_restore = true, force_default_wallpaper = 0, disable_hyprland_logo = true, background_color = "rgb(" .. hue("bg", "161618") .. ")", focus_on_activate = true },
  ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.curve("settle", { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "settle", style = "popin 92%" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "settle" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "settle" })
hl.animation({ leaf = "layers", enabled = true, speed = 2, bezier = "settle", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "settle", style = "slidevert" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "settle", style = "slidevert" })

local run = hl.dsp.exec_cmd
local function ui(what) return run("qs -c tay ipc call ui " .. what) end

-- Shell
hl.bind("SUPER + SUPER_L", ui("launcher"), { release = true })
hl.bind("ALT + F1", ui("launcher"))
hl.bind("SUPER + N", ui("panel"))
hl.bind("SUPER + comma", ui("settings"))
hl.bind("SUPER + V", ui("clipboard"))
hl.bind("SUPER + Tab", ui("overview"))
hl.bind("SUPER + period", ui("emoji"))
hl.bind("SUPER + G", ui("game"))
hl.bind("SUPER + SHIFT + G", ui("games"))
hl.bind("SUPER + SHIFT + F", ui("focus"))
-- Dictation while D is held. Super has to be up as well before the words are typed, or they would be shortcuts.
local ear
hl.bind("SUPER + D", function()
  if ear then return end
  hl.dispatch(ui("dictate down"))
  ear = hl.timer(function()
    if hl.is_key_down("d") or hl.is_key_down("Super_L") then return end
    ear:set_enabled(false); ear = nil
    hl.dispatch(ui("dictate up"))
  end, { timeout = 25, type = "repeat" })
end)
hl.bind("SUPER + SHIFT + R", ui("record"))
hl.bind("SUPER + SHIFT + T", ui("tool text"))
hl.bind("SUPER + SHIFT + P", ui("tool color"))
hl.bind("SUPER + F1", ui("keys"))
hl.bind("CTRL + ALT + Delete", ui("panel"))
hl.bind("SUPER + L", ui("lock"))
hl.bind("SUPER + C", ui("talk"))
hl.bind("SUPER + SHIFT + C", ui("type"))
hl.bind("Escape", hl.dsp.global("tay:esc"), { non_consuming = true,   -- twice stops Claude; apps still get the key
  device = { inclusive = false, list = { "hl-virtual-keyboard-wtype" } } })   -- wtype sends its first letter with Escape's key code

-- Apps
hl.bind("SUPER + Return", run("kitty"))
hl.bind("CTRL + ALT + T", run("kitty"))
hl.bind("SUPER + E", run("dolphin"))
hl.bind("SUPER + B", run("firefox"))
hl.bind("CTRL + ALT + space", run("claude-desktop"))
hl.bind("CTRL + SHIFT + space", run("gtk-launch command-code"))
hl.bind("Print", ui("snip"))
hl.bind("SUPER + SHIFT + S", ui("snip"))

-- A terminal that drops down over everything, on the key left of 1. It keeps running while hidden.
hl.window_rule({ name = "drop", match = { class = "^tay-drop$" }, workspace = "special:drop", float = true, size = "monitor_w*0.62 monitor_h*0.5", move = "monitor_w*0.19 8" })
hl.bind("SUPER + code:49", function()
  for _, w in ipairs(hl.get_windows()) do
    if w.class == "tay-drop" then hl.dispatch(hl.dsp.workspace.toggle_special("drop")); return end
  end
  hl.dispatch(hl.dsp.exec_cmd("kitty --class tay-drop"))
end)

-- Magnifier: Super+Ctrl and the wheel, or + and -.
local function zoom(by)
  return function()
    local now = (tonumber(hl.get_config("cursor.zoom_factor")) or 1) * by
    hl.config({ cursor = { zoom_factor = now < 1.05 and 1 or math.min(now, 10) } })
  end
end
for key, by in pairs({ mouse_down = 1.25, mouse_up = 0.8, plus = 1.25, minus = 0.8 }) do hl.bind("SUPER + CTRL + " .. key, zoom(by), { repeating = true }) end

-- Windows, on the keys KDE used
hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + M", hl.dsp.layout("swapwithmaster"))
-- Alt+Tab shows the windows for as long as Alt is held.
local watch
local function switch(way)
  return function()
    hl.dispatch(hl.dsp.global("tay:" .. way))
    if watch then return end
    watch = hl.timer(function()
      if hl.is_key_down("Alt_L") then return end
      watch:set_enabled(false); watch = nil
      hl.dispatch(hl.dsp.global("tay:switch"))
    end, { timeout = 25, type = "repeat" })
  end
end
hl.bind("ALT + Tab", switch("next"))
hl.bind("ALT + SHIFT + Tab", switch("prev"))
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
  hl.bind("SUPER + " .. key, hl.dsp.window.move({ direction = dir }))
  hl.bind("SUPER + ALT + " .. key, hl.dsp.focus({ direction = dir }))
end
hl.bind("SUPER + SHIFT + left", hl.dsp.window.move({ monitor = "-1" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ monitor = "+1" }))
hl.bind("SUPER + CTRL + left", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
for i = 1, 9 do
  hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
  hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
  hl.bind("SUPER + CTRL + " .. i, ui("layout " .. i))
end
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media keys
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86MonBrightnessUp", ui("brighter"), held)
hl.bind("XF86MonBrightnessDown", ui("darker"), held)
hl.bind("SUPER + plus", ui("brighter"), held)
hl.bind("SUPER + minus", ui("darker"), held)
hl.bind("XF86AudioMute", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", run("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", run("playerctl previous"), { locked = true })

-- Games go fullscreen without borders; small dialogs float.
hl.window_rule({ name = "no-self-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "steam-dialogs", match = { class = "^steam$", title = "^(Friends List|Steam Settings)$" }, float = true })
hl.window_rule({ name = "settings", match = { class = "^org.quickshell$", title = "^(Settings|Welcome)$" }, float = true, size = "960 700", center = true })
hl.window_rule({ name = "pip", match = { title = "^Picture-in-Picture$" }, float = true, pin = true })

-- Not Discord: its updater comes first, so its real window would count as a popup.
-- Popups pop up. Browsers and web apps open floating, because only then a window shows the size it asked for.
-- A small second window stays in the middle, everything else goes to its tile at once.
local popups, asks = { "firefox", "librewolf", "zen", "chromium", "google-chrome", "brave-browser", "vivaldi-stable", "microsoft-edge", "com.anthropic.Claude", "claude-desktop" }, {}
for _, c in ipairs(popups) do asks[c] = true end
hl.window_rule({ name = "popups", match = { class = "^(" .. table.concat(popups, "|") .. ")$" }, float = true, center = true })
hl.on("window.open", function(w)
  if not (w and asks[w.class] and w.floating and w.monitor) or w.title == "Picture-in-Picture" then return end
  local at, small = "address:" .. w.address, w.size.x < w.monitor.width * 0.7 and w.size.y < w.monitor.height * 0.8
  for _, o in ipairs(hl.get_windows()) do
    if small and o.pid == w.pid and o.address ~= w.address then
      if w.size.x == w.size.y and w.size.x < 420 then   -- Firefox sometimes opens them as a tiny square
        hl.dispatch(hl.dsp.window.resize({ x = 560, y = 680, window = at }))
        hl.dispatch(hl.dsp.window.center({ window = at }))
      end
      return
    end
  end
  hl.dispatch(hl.dsp.window.float({ action = "disable", window = at }))
end)
-- File pickers, password questions and small tools.
hl.window_rule({ name = "dialogs", match = { class = "^(xdg-desktop-portal.*|org.freedesktop.impl.portal.*|hyprpolkitagent|org.kde.polkit.*|kdialog|zenity|org.pulseaudio.pavucontrol|org.kde.kdeconnect.*|nm-connection-editor)$" }, float = true, center = true })
hl.window_rule({ name = "dialog-titles", match = { title = "^(Open|Save|Choose|Select) (File|Files|Folder|As|Image|a File).*$|^(Save As|Properties|Preferences)$" }, float = true, center = true })
hl.window_rule({ name = "pins", match = { class = "^org.quickshell$", title = "^Pinned picture.*$" }, float = true, pin = true, border_size = 0 })
