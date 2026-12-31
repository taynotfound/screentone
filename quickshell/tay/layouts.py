#!/usr/bin/env python3
"""Saved layouts: which apps are open, and where.
layouts.py list | save NAME | open NAME|NUMBER | drop NAME | rename OLD NEW     kept in ~/.config/tay-shell/layouts.json"""
import json, os, pathlib, subprocess, sys, time

FILE = pathlib.Path(os.environ.get("XDG_CONFIG_HOME") or "~/.config").expanduser() / "tay-shell/layouts.json"
SKIP = {"org.quickshell", "tay-drop"}   # settings, pinned pictures, drop-down terminal
WAIT, STEADY = 40, 1.2                  # seconds for slow apps; how long a window must stay (Discord shows an updater first)


def ask(what): return json.loads(subprocess.run(["hyprctl", what, "-j"], capture_output=True, text=True).stdout or "[]")
def do(lua): subprocess.run(["hyprctl", "dispatch", lua], capture_output=True)
def say(title, text=""): subprocess.run(["notify-send", "-a", "Layouts", title, text])
def windows(): return [c for c in ask("clients") if c["class"] and c["class"] not in SKIP and c["workspace"]["id"] > 0]


def saved():
    try: return json.loads(FILE.read_text())
    except (OSError, ValueError): return {}


def write(all_):
    FILE.parent.mkdir(parents=True, exist_ok=True)
    tmp = FILE.with_suffix(".tmp"); tmp.write_text(json.dumps(all_, indent=2, ensure_ascii=False)); tmp.replace(FILE)


def desktop_ids():
    """window class (lower case) -> id of the app's desktop file"""
    dirs = [os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")] + (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":")
    ids, extra = {}, {}
    for d in dirs:
        root = pathlib.Path(d) / "applications"
        for f in sorted(root.rglob("*.desktop")):
            app = str(f.relative_to(root)).replace("/", "-")[:-8]
            ids.setdefault(app.lower(), app)
            try: text = f.read_text(errors="replace").split("\n[", 1)[0]
            except OSError: continue
            for line in text.splitlines():
                if line.startswith("StartupWMClass="): extra.setdefault(line[15:].strip().lower(), app)
    return {**ids, **extra}


def order(tiles, mon):
    """Main window first, then right and left in turn: the order in which the centred layout fills up."""
    main = max(tiles, key=lambda c: (c["size"][0] * c["size"][1], -abs(c["at"][0] + c["size"][0] / 2 - mon["x"] - mon["width"] / mon["scale"] / 2)))
    side = lambda right: sorted((c for c in tiles if c is not main and (c["at"][0] > main["at"][0]) == right), key=lambda c: c["at"][1])
    r, l, out = side(True), side(False), [main]
    while r or l:
        if r: out.append(r.pop(0))
        if l: out.append(l.pop(0))
    return out


def save(name):
    ids, mons, out = desktop_ids(), {m["id"]: m for m in ask("monitors")}, []
    spots = {}
    for c in windows():
        if c["monitor"] in mons: spots.setdefault((c["monitor"], c["workspace"]["id"]), []).append(c)
    for (m, ws), cs in sorted(spots.items()):
        mon, tiles = mons[m], [c for c in cs if not c["floating"]]
        for c in (order(tiles, mon) if tiles else []) + [c for c in cs if c["floating"]]:
            app = ids.get(c["class"].lower()) or ids.get(c["initialClass"].lower())
            if not app: continue   # nothing to start it with
            out.append({"app": app, "class": c["class"], "screen": mon["name"], "workspace": ws, "full": c["fullscreen"] == 2,
                        "float": [c["at"][0] - mon["x"], c["at"][1] - mon["y"], *c["size"]] if c["floating"] else None})
    if not out: say("Nothing to save", "No apps are open"); return 1
    write({**saved(), name: out})


def place(e, address, mons):
    at = f'window = "address:{address}"'
    do(f'hl.dsp.window.move({{ workspace = {e["workspace"]}, {at}, follow = false }})')
    here = next((w["monitor"] for w in ask("workspaces") if w["id"] == e["workspace"]), None)
    if e["screen"] in mons and here != e["screen"]: do(f'hl.dsp.workspace.move({{ workspace = {e["workspace"]}, monitor = "{e["screen"]}" }})')
    do(f'hl.dsp.window.float({{ action = "{"enable" if e["float"] else "disable"}", {at} }})')
    if e["float"] and e["screen"] in mons:
        x, y, w, h = e["float"]; m = mons[e["screen"]]
        do(f"hl.dsp.window.resize({{ x = {w}, y = {h}, {at} }})")
        do(f'hl.dsp.window.move({{ x = {x + m["x"]}, y = {y + m["y"]}, {at} }})')


def open_(name):
    all_ = saved()
    if name.isdigit() and name not in all_: name = dict(enumerate(all_, 1)).get(int(name), name)
    if name not in all_: say("No such layout", "Save one in Settings, Layouts"); return 1
    todo, mons = [dict(e) for e in all_[name]], {m["name"]: m for m in ask("monitors")}
    free = windows()
    for e in todo:   # what is already open only moves
        w = next((c for c in free if c["class"] == e["class"]), None)
        if w: free.remove(w); e["address"] = w["address"]
        else: subprocess.Popen(["gtk-launch", e["app"]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    old, seen, end = {c["address"] for c in free}, {}, time.time() + WAIT
    while time.time() < end and any("address" not in e for e in todo):
        time.sleep(0.3)
        now = {c["address"]: c for c in windows() if c["address"] not in old}
        for e in todo:
            if e.get("address") not in now: e.pop("address", None)   # it was only the updater
        taken = {e.get("address") for e in todo}
        for a, c in now.items():
            if a in taken or time.time() - seen.setdefault(a, time.time()) < STEADY: continue
            e = next((e for e in todo if "address" not in e and e["class"] == c["class"]), None)
            if e: e["address"] = a
    spots = {}
    for e in todo:
        if "address" in e: spots.setdefault(e["workspace"], []).append(e)
    for es in spots.values():
        for e in es: place(e, e["address"], mons)
        want = [e["address"] for e in es if not e["float"]]
        for i in range(len(want)):   # moving shuffles them, so each one swaps into its spot
            tiles = [c for c in windows() if c["workspace"]["id"] == es[0]["workspace"] and not c["floating"]]
            mon = next((m for m in mons.values() if tiles and m["id"] == tiles[0]["monitor"]), None)
            now = [c["address"] for c in order(tiles, mon) if c["address"] in want] if mon else []
            if len(now) == len(want) and now[i] != want[i]: do(f'hl.dsp.window.swap({{ window = "address:{want[i]}", target = "address:{now[i]}" }})')
        for e in es:
            if e["full"]: do(f'hl.dsp.window.fullscreen({{ mode = "fullscreen", action = "set", window = "address:{e["address"]}" }})')
    lost = [e["app"] for e in todo if "address" not in e]
    if lost: say(f"{name} is not complete", "Did not open: " + ", ".join(lost)); return 1


def main(a):
    what, name = a[0] if a else "", a[1].strip() if len(a) > 1 else ""
    if what == "list": print(json.dumps([{"name": n, "apps": [e["app"] for e in es]} for n, es in saved().items()])); return 0
    if not name: print(__doc__); return 2
    if what == "save": return save(name)
    if what == "open": return open_(name)
    if what == "drop": write({n: v for n, v in saved().items() if n != name}); return 0
    if what == "rename" and len(a) > 2 and a[2].strip(): write({a[2].strip() if n == name else n: v for n, v in saved().items()}); return 0
    print(__doc__); return 2


if __name__ == "__main__": sys.exit(main(sys.argv[1:]) or 0)
