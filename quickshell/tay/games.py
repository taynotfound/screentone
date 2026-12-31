#!/usr/bin/env python3
"""Lists the installed games of Steam and Heroic as JSON: name, cover, how to start them, and what is wrong with them."""
import hashlib, json, os, pathlib, re, sys

HOME = pathlib.Path.home()
TOOL = re.compile(r"^(Proton\b|Steam Linux Runtime|Steamworks|appid_)", re.I)


def values(text):
    """The first value of every name in a Steam file, whatever block it is in"""
    out = {}
    for k, v in re.findall(r'"([^"]+)"\s+"((?:[^"\\]|\\.)*)"', text): out.setdefault(k.lower(), v.replace("\\\\", "\\").replace('\\"', '"'))
    return out


def slow(path):
    """True on a hard drive with spinning discs"""
    try:
        dev = os.stat(path).st_dev; p = pathlib.Path(f"/sys/dev/block/{os.major(dev)}:{os.minor(dev)}")
        if not p.exists():   # btrfs has no device number of its own
            best = max((l.split() for l in open("/proc/self/mounts") if str(path).startswith(l.split()[1].replace("\\040", " ").rstrip("/") + "/")), key=lambda m: len(m[1]))
            p = pathlib.Path("/sys/class/block") / os.path.basename(os.path.realpath(best[0]))
        p = p.resolve()
        while not (p / "queue/rotational").exists() and p != p.parent: p = p.parent
        return (p / "queue/rotational").read_text().strip() == "1"
    except (OSError, ValueError): return False


def steam():
    root = next((p for p in (HOME / ".local/share/Steam", HOME / ".steam/steam", HOME / ".var/app/com.valvesoftware.Steam/.local/share/Steam") if (p / "steamapps").is_dir()), None)
    if not root: return
    libs = [root]
    for f in (root / "config/libraryfolders.vdf", root / "steamapps/libraryfolders.vdf"):
        if f.exists(): libs += [pathlib.Path(p) for p in re.findall(r'"path"\s+"([^"]+)"', f.read_text(errors="replace"))]
    seen = set()
    for lib in libs:
        for f in sorted((lib / "steamapps").glob("appmanifest_*.acf")):
            v = values(f.read_text(errors="replace")); id = v.get("appid", "")
            if id in seen or not id.isdigit() or TOOL.match(v.get("name", "")): continue
            seen.add(id)
            flags, folder = int(v.get("stateflags") or 0), lib / "steamapps/common" / v.get("installdir", "?")
            wrong = ""
            if flags & 2: wrong = "Needs an update"
            elif not flags & 4: wrong = "Not fully installed"
            elif not folder.is_dir(): wrong = "Its files are gone"
            elif id == "227300" and not (folder / "bin/win_x64").is_dir() and (HOME / "Applications").is_dir() and any((HOME / "Applications").glob("HaulMP*")): wrong = "Linux version, HaulMP needs the Windows one"
            covers = [c for n in ("library_600x900.jpg", "library_capsule.jpg") for c in sorted((root / "appcache/librarycache" / id).glob("**/" + n))]
            yield {"id": "steam:" + id, "name": v["name"], "from": "Steam", "cover": covers[0].as_uri() if covers else f"https://shared.steamstatic.com/store_item_assets/steam/apps/{id}/library_600x900.jpg", "run": ["steam", "steam://rungameid/" + id],
                   "size": int(v.get("sizeondisk") or 0), "last": int(v.get("lastplayed") or 0), "wrong": wrong, "slow": slow(folder)}


def heroic():
    base = next((p for p in (HOME / ".config/heroic", HOME / ".var/app/com.heroicgameslauncher.hgl/config/heroic") if p.is_dir()), None)
    if not base: return
    def load(name):
        try: return json.loads((base / name).read_text())
        except (OSError, ValueError): return {}
    def art(info):
        url = info.get("art_square") or info.get("art_cover") or ""
        local = base / "images-cache" / hashlib.sha256(url.encode()).hexdigest()
        return local.as_uri() if url and local.exists() else url if url.startswith("https://") else ""
    try: played = json.loads((base / "store/timestamp.json").read_text())
    except (OSError, ValueError): played = {}
    for runner, store, key in (("legendary", "legendary_library", "library"), ("gog", "gog_library", "games"), ("nile", "nile_library", "library"), ("sideload", None, "games")):
        lib = load(f"store_cache/{store}.json") if store else load("sideload_apps/library.json")
        for g in (lib.get(key) or []):
            name = g.get("app_name"); info = g.get("install") or {}
            if runner == "legendary": info = {**info, **(load("legendaryConfig/legendary/installed.json").get(name) or {})}
            if not name or not (g.get("is_installed") or info.get("install_path")) or info.get("is_dlc") or name == "gog-redist": continue
            folder = info.get("install_path") or g.get("folder_name") or ""
            yield {"id": f"{runner}:{name}", "name": g.get("title") or name, "from": "Heroic", "cover": art(g), "run": ["heroic", "--no-gui", f"heroic://launch/{runner}/{name}"],
                   "size": info["install_size"] if isinstance(info.get("install_size"), int) else 0, "last": stamp(played.get(name)), "wrong": "" if not folder or os.path.isdir(folder) else "Its drive is not connected", "slow": bool(folder) and slow(folder)}


def stamp(entry):
    import datetime
    try: return int(datetime.datetime.fromisoformat(entry["lastPlayed"].replace("Z", "+00:00")).timestamp())
    except (TypeError, KeyError, ValueError, AttributeError): return 0


if __name__ == "__main__":
    if sys.argv[1:] == ["test"]:
        assert values('"AppState" { "name" "A \\"b\\"" "StateFlags" "6" }') == {"name": 'A "b"', "stateflags": "6"}
        assert TOOL.match("Proton 11.0") and TOOL.match("Steam Linux Runtime 4.0") and not TOOL.match("Protonaut")
        assert stamp({"lastPlayed": "2026-01-01T00:00:00.000Z"}) == 1767225600 and stamp(None) == 0
        print("ok"); sys.exit()
    games = {}
    for source in (steam, heroic):
        try:
            for g in source(): games[g["id"]] = g
        except (OSError, ValueError, KeyError) as e: print(source.__name__, e, file=sys.stderr)   # one broken launcher does not hide the other
    print(json.dumps(sorted(games.values(), key=lambda g: (-g["last"], g["name"].lower()))))
