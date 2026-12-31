#!/usr/bin/env python3
"""Gives every other program the desktop's colours: terminal, prompt, editor, system monitor, apps, lock and login screen.
theme.py '{"light": false, "bg": "#161618", "raised": …, "line": …, "text": …, "dim": …, "accent": …}'
Only the values of known names are replaced, so own changes in those files stay."""
import colorsys, json, os, pathlib, re, signal, subprocess, sys

HOME = pathlib.Path(os.environ["HOME"]); CONF = pathlib.Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
STATE = CONF / "tay-shell/theme.json"
LOGIN = pathlib.Path("/usr/share/sddm/themes/tay/theme.conf.user")   # install.sh gives it to the user
DARK = dict(red="#f0718a", green="#8fcf9f", yellow="#e6c07a", blue="#8fa8ff", cyan="#7cc8d6", low="#6a6a73",
            red2="#ff8fa3", green2="#a9e0b6", yellow2="#f2d294", blue2="#acbfff", cyan2="#9bdbe6", black="#2c2c30", white="#d6d6da")
LIGHT = dict(red="#b3264a", green="#2c7a3f", yellow="#8a5a00", blue="#2f55c4", cyan="#14707f", low="#7b7b85",
             red2="#c93a5e", green2="#3a8f4f", yellow2="#a06a00", blue2="#4468d6", cyan2="#1f8496", black="#1b1b1f", white="#6f6f79")


def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
def mix(a, b, t): return "#%02x%02x%02x" % tuple(round(x + (y - x) * t) for x, y in zip(rgb(a), rgb(b)))


def put(path, values, form):
    """form: regex with one group before the value and one after; {} is the name."""
    if not path.exists(): return
    old = new = path.read_text()
    for k, v in values.items(): new = re.sub(form.format(re.escape(k)), lambda m: m[1] + v + m[2], new, flags=re.M)
    if new != old:
        real = path.resolve()
        if not os.access(real.parent, os.W_OK): real.write_text(new); return
        tmp = real.with_name(real.name + ".tmp")
        tmp.write_text(new); tmp.chmod(real.stat().st_mode & 0o777); tmp.replace(real)


def apply(p):
    p = {**(LIGHT if p["light"] else DARK), **p}
    p["soft"], p["deep"] = mix(p["accent"], p["text"], .35), mix(p["accent"], p["bg"], .35)
    put(CONF / "kitty/kitty.conf", {
        "background": p["bg"], "foreground": p["text"], "cursor": p["accent"], "cursor_text_color": p["bg"], "selection_background": p["accent"],
        "selection_foreground": p["bg"], "url_color": p["accent"], "active_tab_foreground": p["accent"], "active_tab_background": p["bg"],
        "inactive_tab_foreground": p["dim"], "inactive_tab_background": p["bg"], "color0": p["black"], "color1": p["red"], "color2": p["green"], "color3": p["yellow"],
        "color4": p["blue"], "color5": p["accent"], "color6": p["cyan"], "color7": p["white"], "color8": p["low"], "color9": p["red2"], "color10": p["green2"],
        "color11": p["yellow2"], "color12": p["blue2"], "color13": p["soft"], "color14": p["cyan2"], "color15": p["text"]}, r"^({}\s+)#[0-9a-fA-F]{{6}}()")
    grad = {f"{n}_{s}": c for n in ("temp", "cpu", "free", "cached", "available", "used", "download", "upload", "process")
            for s, c in (("start", p["deep"]), ("mid", p["accent"]), ("end", p["soft"]))}
    put(CONF / "btop/themes/tay.theme", {**grad, "main_bg": p["bg"], "main_fg": p["text"], "title": p["text"], "hi_fg": p["accent"], "selected_bg": p["line"], "selected_fg": p["text"],
        "inactive_fg": p["low"], "graph_text": p["dim"], "meter_bg": p["line"], "proc_misc": p["accent"],
        **{k: p["line"] for k in ("cpu_box", "mem_box", "net_box", "proc_box", "div_line")}}, r'(theme\[{}\]=")#[0-9a-fA-F]{{6}}(")')
    put(CONF / "starship.toml", {"text": p["text"], "accent": p["accent"], "dim": p["dim"], "low": p["low"], "red": p["red"]}, r'^({} = ")#[0-9a-fA-F]{{6}}(")')
    put(CONF / "fish/conf.d/tay.fish", {k: v[1:] for k, v in {"command": p["accent"], "param": p["text"], "quote": p["soft"], "comment": p["low"], "error": p["red"], "autosuggestion": p["low"]}.items()},
        r"(fish_color_{} )[0-9a-fA-F]{{6}}()")
    put(CONF / "hypr/hyprlock.conf", {k: v[1:] for k, v in {"bg": p["bg"], "raised": p["raised"], "line": p["line"], "text": p["text"], "dim": p["dim"], "accent": p["accent"]}.items()},
        r"^(\${} = rgb\()[0-9a-fA-F]{{6}}(\))")
    put(LOGIN, {k: p[k] for k in ("bg", "raised", "line", "text", "dim", "accent")}, r"^({}=)#[0-9a-fA-F]{{6}}()") if os.access(LOGIN, os.W_OK) else None
    kde(p); gtk(p)
    subprocess.run(["pkill", "-USR1", "-x", "kitty"])   # open terminals reread their colours
    v = re.findall(r"\d+", subprocess.run(["btop", "--version"], capture_output=True, text=True).stdout) if pathlib.Path("/usr/bin/btop").exists() else []
    if [int(x) for x in v[:2]] >= [1, 4]: subprocess.run(["pkill", "-USR2", "-x", "btop"])   # older ones would close


def kde(p):
    """[Colors:…] in kdeglobals, for Dolphin and the other KDE apps"""
    path = CONF / "kdeglobals"
    if not path.exists(): return
    alt = {"Selection": p["accent"], "Tooltip": p["bg"], "Window": p["bg"]}
    normal = {"Button": p["line"], "Selection": p["accent"], "Tooltip": p["raised"], "Window": p["raised"]}
    def values(s):
        on = s == "Selection"   # text on the accent
        return {"BackgroundNormal": normal.get(s, p["bg"]), "BackgroundAlternate": alt.get(s, p["raised"]), "DecorationFocus": p["accent"], "DecorationHover": p["accent"],
                "ForegroundActive": p["bg"] if on else p["accent"], "ForegroundInactive": p["bg"] if on else p["dim"], "ForegroundLink": p["bg"] if on else p["accent"], "ForegroundNegative": p["red"],
                "ForegroundNeutral": p["yellow"], "ForegroundNormal": p["bg"] if on else p["text"], "ForegroundPositive": p["green"], "ForegroundVisited": p["bg"] if on else p["dim"]}
    old, out, sec, now = path.read_text(), [], "", {}
    for line in old.split("\n"):
        if m := re.match(r"\[(.*)\]$", line): sec = m[1]; now = values(sec[7:]) if re.fullmatch(r"Colors:\w+", sec) else {"Theme": "breeze" if p["light"] else "breeze-dark"} if sec == "Icons" else {"AccentColor": p["accent"]} if sec == "General" else {}
        elif "=" in line and (k := line.split("=", 1)[0]) in now: line = f"{k}={','.join(map(str, rgb(now[k]))) if now[k][0] == '#' else now[k]}"
        out.append(line)
    if (new := "\n".join(out)) != old: path.write_text(new)
    subprocess.run(["dbus-send", "--session", "--type=signal", "/KGlobalSettings", "org.kde.KGlobalSettings.notifyChange", "int32:0", "int32:0"], stderr=subprocess.DEVNULL)


def gtk(p):
    h, l, s = colorsys.rgb_to_hls(*(x / 255 for x in rgb(p["accent"]))); h *= 360
    name = "slate" if s < .15 else next(n for top, n in ((18, "red"), (42, "orange"), (68, "yellow"), (160, "green"), (195, "teal"), (240, "blue"), (290, "purple"), (340, "pink"), (361, "red")) if h < top)
    for k, v in {"color-scheme": "prefer-light" if p["light"] else "prefer-dark", "gtk-theme": "adw-gtk3" if p["light"] else "adw-gtk3-dark", "accent-color": name, "icon-theme": "breeze" if p["light"] else "breeze-dark"}.items():
        subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", k, v], stderr=subprocess.DEVNULL)


def main(text):
    p = json.loads(text)
    assert all(re.fullmatch(r"#[0-9a-f]{6}", p[k]) for k in ("bg", "raised", "line", "text", "dim", "accent")), "colours look like #a978ff"
    new = json.dumps(p, indent=1)
    if STATE.exists() and STATE.read_text() == new: return
    STATE.parent.mkdir(parents=True, exist_ok=True); STATE.write_text(new)   # Hyprland and Neovim read this one
    apply(p)


if __name__ == "__main__": main(sys.argv[1])
