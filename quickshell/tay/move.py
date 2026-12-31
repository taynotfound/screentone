#!/usr/bin/env python3
"""Moves a Screentone desktop to another PC in one file.
move.py save FILE | load FILE | look FILE | apps FILE | waiting | later | test
"look" brings back settings, look, fonts and sounds. "apps" installs the apps. "load" does both.
Passwords, logins, browser data and documents never go into the file."""
import io, json, os, re, shutil, subprocess, sys, tarfile, tempfile, time
from pathlib import Path, PurePosixPath

HOME = Path.home()
SET = ".config/tay-shell/settings.json"
WAIT = HOME / ".config/tay-shell/move.screentone"   # the installer leaves the file here for the first login
LATER = HOME / ".config/tay-shell/move-later.screentone"   # asked once; Settings offers it from here on
CONFIGS = [(".config/kitty/kitty.conf", "kitty/kitty.conf"), (".config/fish/conf.d/tay.fish", "fish/tay.fish"), (".config/starship.toml", "fish/starship.toml"),
           (".config/btop/btop.conf", "btop/btop.conf"), (".config/hypr/hyprland.lua", "hypr/hyprland.lua"), (".config/hypr/hyprlock.conf", "hypr/hyprlock.conf")]
FILES = [".config/mimeapps.list", ".config/MangoHud/MangoHud.conf"]
MEDIA = r"png|jpe?g|webp|avif|bmp|gif|svg|mp4|webm|mkv|wav|ogg|oga|opus|mp3|flac"
CARRY = ".local/share/screentone/carried/"
FONTS = ".local/share/fonts/"
ALLOWED = [re.compile(p) for p in (
    *(re.escape(f) + "$" for f in [SET, *FILES, *(c for c, _ in CONFIGS)]),
    re.escape(".config/nvim/") + r".+\.(lua|json|vim|toml)$", re.escape(FONTS) + r".+\.(ttf|otf|ttc|woff2?)$", re.escape(CARRY) + r"[^/]+\.(" + MEDIA + ")$")]
SECRET = re.compile(rb"(?i)(api[_-]?key|token|secret|passw(or)?d)\w*[\"']?\s*[:= ]\s*[\"']?[A-Za-z0-9_\-/+]{12,}|BEGIN [A-Z ]*PRIVATE KEY")
# These belong to the hardware or to the base system, which the installer picks for the new PC.
HARDWARE = re.compile(r"^(linux|nvidia|lib32-nvidia|opencl-|lib32-opencl-|amd-ucode|intel-ucode|mesa|lib32-mesa|vulkan-|lib32-vulkan-|libva-|xf86-|limine|grub|refind|systemd-boot|efibootmgr|mkinitcpio|dracut|cachyos-|chwd|base$|btrfs|snap|scx|sof-|plymouth|memtest|zram|f2fs|xfs|cryptsetup|lvm2|mdadm|sddm|plasma-login)")
NAME = re.compile(r"^[a-z0-9@_+][a-z0-9@._+-]{0,200}$")
FLAT = re.compile(r"^[A-Za-z_][\w-]*(\.[A-Za-z_][\w-]*){2,}$")
BIG = 60e6


def out(*cmd):
    try: return subprocess.run(cmd, capture_output=True, text=True).stdout.split("\n")
    except FileNotFoundError: return []


def lists():
    pick = lambda flag: [p for p in out("pacman", flag) if p and not HARDWARE.match(p)]
    return {"repo": pick("-Qqen"), "aur": [p for p in pick("-Qqem") if not p.endswith("-debug")], "flatpak": sorted({a for a in out("flatpak", "list", "--app", "--columns=application") if FLAT.match(a)})}


def source():
    try: return Path((HOME / ".config/tay-shell/source").read_text().strip())
    except OSError: return Path("/nonexistent")


def save(file):
    src, left, put = source(), [], {}
    def add(rel, data=None):
        p = HOME / rel
        try: data = p.read_bytes() if data is None else data
        except OSError: return
        if len(data) > BIG or (p.suffix.lower() not in (".ttf", ".otf", ".ttc", ".woff", ".woff2") and not rel.startswith(CARRY) and SECRET.search(data)): left.append(rel)
        else: put[rel] = data
    # Pictures and sounds the settings point to come along, and the settings point to the copies
    names = {}
    def carry(m):
        p = Path(json.loads('"' + m[0].replace('\\"', "") + '"') if "\\" in m[0] else m[0])
        if not p.is_file(): return m[0]
        if p not in names:
            rel = CARRY + f"{len(names)}-" + (re.sub(r"[^A-Za-z0-9._-]", "_", p.name)[-80:])
            add(rel, p.read_bytes() if p.stat().st_size < BIG else b"x" * int(BIG + 1))
            if rel not in put: left[-1] = str(p.relative_to(HOME)); return m[0]
            names[p] = "@HOME@/" + rel
        return names[p]
    try: text = (HOME / SET).read_text()
    except OSError: text = "{}"
    text = re.sub(re.escape(str(HOME)) + r"/[^\"\\]+?\.(?:" + MEDIA + r")(?=[\"\\])", carry, text, flags=re.I)
    add(SET, text.replace(str(HOME) + "/", "@HOME@/").encode())
    for rel in FILES: add(rel)
    for rel, original in CONFIGS:   # only what was changed by hand; the rest comes with Screentone
        a, b = HOME / rel, src / original
        if a.is_file() and not (b.is_file() and a.read_bytes() == b.read_bytes()): add(rel)
    for p in sorted((HOME / ".config/nvim").rglob("*")):
        rel, b = str(p.relative_to(HOME)), src / "nvim" / p.relative_to(HOME / ".config/nvim")
        if p.is_file() and allowed(rel) and not (b.is_file() and p.read_bytes() == b.read_bytes()): add(rel)
    for p in sorted((HOME / FONTS).rglob("*")):
        rel = str(p.relative_to(HOME))
        if p.is_file() and allowed(rel): add(rel)
    about = {"screentone": 1, "date": time.strftime("%Y-%m-%d"), **lists()}
    file = Path(file); part = file.with_name(file.name + ".part")
    try:
        with open(os.open(part, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "wb") as raw, tarfile.open(fileobj=raw, mode="w:gz") as t:
            for name, data in [("about.json", json.dumps(about, indent=1).encode()), *(("files/" + r, d) for r, d in put.items())]:
                i = tarfile.TarInfo(name); i.size = len(data); i.mode = 0o600; i.mtime = int(time.time()); t.addfile(i, io.BytesIO(data))
            t.close(); raw.flush(); os.fsync(raw.fileno())   # it may be on a stick that is pulled out next
        part.replace(file)
    except OSError as e:
        part.unlink(missing_ok=True); return {"error": f"It could not be saved there: {e.strerror}"}
    return {"file": str(file), "size": file.stat().st_size, "apps": sum(len(about[k]) for k in ("repo", "aur", "flatpak")), "left": left}


def allowed(rel):
    return ".." not in PurePosixPath(rel).parts and not rel.startswith("/") and any(p.match(rel) for p in ALLOWED)


def read(file):
    """The lists and the allowed files. Everything else in the file is ignored, links too."""
    files, about, total = {}, None, 0
    try:
        with tarfile.open(file, "r:gz") as t:
            for m in t:
                total += m.size
                if total > 3e9: raise ValueError
                if not m.isreg(): continue
                if m.name == "about.json": about = json.load(t.extractfile(m))
                elif m.name.startswith("files/") and allowed(m.name[6:]): files[m.name[6:]] = t.extractfile(m).read()
        assert isinstance(about, dict) and about["screentone"] == 1
    except (OSError, tarfile.TarError, EOFError, ValueError, KeyError, AssertionError): sys.exit("This is not a file that Screentone saved, or it is damaged.")
    good = lambda k, r: [p for p in about.get(k, []) if isinstance(p, str) and r.match(p)]
    return {"date": str(about.get("date", ""))[:10], "repo": [p for p in good("repo", NAME) if not HARDWARE.match(p)], "aur": [p for p in good("aur", NAME) if not HARDWARE.match(p)], "flatpak": good("flatpak", FLAT)}, files


def look(file):
    _, files = read(file)
    for rel, data in files.items():
        p = HOME / rel
        if rel == SET:
            try: new = json.loads(data.replace(b"@HOME@", str(HOME).encode()))
            except ValueError: continue
            try: old = json.loads(p.read_text())
            except (OSError, ValueError): old = {}
            data = json.dumps({**old, **new, "welcomed": True}).encode()
        if rel == ".config/hypr/hyprland.lua": p = p.with_name("hyprland.lua.from-old-pc")   # an older one could break the shortcuts
        if p.is_symlink(): continue
        p.parent.mkdir(parents=True, exist_ok=True)
        if p.exists() and p.read_bytes() != data:
            keep = p.with_name(p.name + ".before-tay")
            if keep.exists(): keep = p.with_name(p.name + time.strftime(".before-tay.%Y%m%d-%H%M%S"))
            shutil.copy2(p, keep)
        tmp = p.with_name(p.name + ".new"); tmp.write_bytes(data); tmp.replace(p)
    subprocess.run(["fc-cache", str(HOME / FONTS)], stderr=subprocess.DEVNULL)
    print("Settings, look, fonts and sounds are here.")
    if ".config/hypr/hyprland.lua" in files: print("Your own hyprland.lua is next to the new one, ending in .from-old-pc")


def apps(file):
    a, _ = read(file)
    if Path(file) == WAIT: WAIT.replace(LATER)
    have = set(out("pacman", "-Qq")); known = set(out("pacman", "-Slq"))
    repo = [p for p in a["repo"] if p not in have and p in known]
    aur = [p for p in a["aur"] if p not in have]
    flat = [p for p in a["flatpak"] if p not in out("flatpak", "list", "--app", "--columns=application")]
    gone = [p for p in a["repo"] if p not in have and p not in known]
    helper = shutil.which("paru") or shutil.which("yay")
    if not repo + aur + flat: print("All apps are here already."); LATER.unlink(missing_ok=True); return
    for title, l in (("From CachyOS", repo), ("From the AUR, built by other users", aur), ("Flatpak", flat)):
        if l: print(f"\n\033[35m{title}: {len(l)}\033[0m\n  " + " ".join(l))
    if input("\nInstall them now? It asks for your password. Type yes: ").strip().lower() != "yes":
        print("Nothing was installed. Settings, New PC opens this again."); return
    bad = []
    if repo and subprocess.run(["sudo", "pacman", "-Syu", "--needed", "--noconfirm", *repo]).returncode:   # one that clashes would stop all, so one by one
        bad += [p for p in repo if subprocess.run(["sudo", "pacman", "-S", "--needed", "--noconfirm", p]).returncode]
    if flat:
        if not shutil.which("flatpak"): subprocess.run(["sudo", "pacman", "-S", "--needed", "--noconfirm", "flatpak"])
        subprocess.run(["flatpak", "remote-add", "--user", "--if-not-exists", "flathub", "https://dl.flathub.org/repo/flathub.flatpakrepo"])
        bad += [p for p in flat if subprocess.run(["flatpak", "install", "--user", "-y", "--noninteractive", "flathub", p]).returncode]
    if aur and not helper: bad += aur
    elif aur: bad += [p for p in aur if subprocess.run([helper, "-S", "--needed", p]).returncode]   # paru shows each recipe before it builds
    if not bad: LATER.unlink(missing_ok=True)
    print("\n\033[35mDone.\033[0m" + (f"\nThese did not work: {' '.join(bad)}" if bad else "") + (f"\nThese no longer exist: {' '.join(gone)}" if gone else ""))


def test():
    global HOME
    with tempfile.TemporaryDirectory() as d:
        old, new = Path(d, "old"), Path(d, "new"); f = Path(d, "a b.screentone")
        def w(p, t): p.parent.mkdir(parents=True, exist_ok=True); p.write_text(t)
        w(old / "Pics/my cat.png", "cat"); w(old / "ring.ogg", "ring"); w(old / FONTS / "x/A.ttf", "font token=aaaaaaaaaaaaaaaaaaaa")
        w(old / SET, json.dumps({"wallImage": f"{old}/Pics/my cat.png", "soundsOwn": json.dumps({"note": f"{old}/ring.ogg"}), "gap": 9, "gone": f"{old}/no.png"}))
        w(old / ".config/hypr/hyprland.lua", "mine"); w(old / ".config/fish/conf.d/tay.fish", "set -x API_TOKEN abcdefabcdef123456"); w(old / ".ssh/id_ed25519", "x")
        HOME = old; r = save(f)
        assert r["left"] == [".config/fish/conf.d/tay.fish"], r
        assert oct(f.stat().st_mode & 0o777) == "0o600"
        w(new / SET, json.dumps({"gap": 1, "kbLayout": "de"})); w(new / ".config/hypr/hyprland.lua", "shipped")
        HOME = new; look(f); s = json.loads((new / SET).read_text())
        assert s["gap"] == 9 and s["kbLayout"] == "de" and Path(s["wallImage"]).read_text() == "cat", s
        assert Path(json.loads(s["soundsOwn"])["note"]).read_text() == "ring" and s["gone"] == f"{new}/no.png"
        assert (new / ".config/hypr/hyprland.lua").read_text() == "shipped" and (new / ".config/hypr/hyprland.lua.from-old-pc").read_text() == "mine"
        assert (new / FONTS / "x/A.ttf").exists() and not (new / ".ssh").exists() and str(old) not in (new / SET).read_text()
        # a file made to do harm
        with tarfile.open(f, "w:gz") as t:
            def a(n, b, **k):
                i = tarfile.TarInfo(n); i.size = len(b)
                for x, v in k.items(): setattr(i, x, v)
                t.addfile(i, io.BytesIO(b))
            a("about.json", json.dumps({"screentone": 1, "repo": ["ok", "--config=/x", "nvidia-dkms", 5], "aur": ["../x"], "flatpak": ["org.a.B", "-y"]}).encode())
            for n in ("files/.ssh/authorized_keys", "files/.config/nvim/../../.bashrc.lua", "files//etc/x.ttf", "files/.config/autostart/x.desktop"): a(n, b"evil")
            a("files/" + FONTS + "l.ttf", b"", type=tarfile.SYMTYPE, linkname="/etc/passwd")
        info, files = read(f)
        assert files == {} and info["repo"] == ["ok"] and info["aur"] == [] and info["flatpak"] == ["org.a.B"], (info, files)
    print("ok")


if __name__ == "__main__":
    what, file = (sys.argv[1:] + ["", ""])[:2]
    if what == "save": print(json.dumps(save(file)))
    elif what == "look": look(file)
    elif what == "apps": apps(file)
    elif what == "load": look(file); apps(file)
    elif what in ("waiting", "later"): p = WAIT if what == "waiting" else LATER; print(p if p.exists() else "")
    elif what == "test": test()
    else: print(__doc__)
