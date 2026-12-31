#!/usr/bin/env python3
"""Screentone's fastfetch: a 3D globe drawn live in ASCII, lit by a small ball that circles it.
It plays until a key is pressed (the key still reaches the shell) or for 20 seconds.   globe.py [--still] [seconds]"""
import json, math, os, re, select, shutil, subprocess, sys, termios, time, tty

W, H, ASPECT, SPAN = 46, 17, 2.33, 1.44        # cells, height of a cell against its width, half of what is visible
RAMP = ".,'ircxzoaXO08@"      # none of these pairs melt together in coding fonts
ACC, DARK, WHITE = (169, 120, 255), (58, 44, 86), (250, 247, 255)
mix = lambda a, b, t: tuple(round(x + (y - x) * t) for x, y in zip(a, b))
try:   # the desktop's own colours
    T = json.load(open(os.path.expanduser("~/.config/tay-shell/theme.json"))); C = lambda k: tuple(bytes.fromhex(T[k][1:]))
    ACC, DARK, WHITE = C("accent"), mix(C("bg"), C("accent"), 0.27), mix(C("accent"), C("text"), 0.95)
except (OSError, ValueError, KeyError): pass
SHADE = [mix(DARK, ACC, i / 18) if i < 18 else mix(ACC, WHITE, (i - 18) / 13) for i in range(32)]
SHADE = ["\x1b[38;2;%d;%d;%dm" % c for c in SHADE]

def cells():
    """Every cell, with its point on the globe if it shows it. The globe stays in place, so once is enough."""
    k = 2 * SPAN / W
    for r in range(H):
        for c in range(W):
            x, y = (c + 0.5 - W / 2) * k, -(r + 0.5 - H / 2) * k * ASPECT; q = 1 - x * x - y * y
            yield r, c, x, y, math.sqrt(q) if q > 0 else None
GRID = list(cells())
TILT, LEAN = 0.32, 0.42
ct, st = math.cos(TILT), math.sin(TILT)

def frame(t):
    o = t * 1.25 + 0.9; bx, bz = 1.28 * math.cos(o), 1.28 * math.sin(o)
    by, bz = -math.sin(LEAN) * bz, math.cos(LEAN) * bz; bx, by = bx * 0.96 + by * 0.28, by * 0.96 - bx * 0.28
    size = 0.13 * (1 + bz * 0.18); rows, last = [[] for _ in range(H)], [None] * H
    for r, c, x, y, z in GRID:
        ch, s = " ", None; bd = math.hypot(x - bx, y - by)
        if bd < size and (z is None or bz > 0): ch, s = "@", 31
        elif z is not None:
            dx, dy, dz = bx - x, by - y, bz - z; far = math.sqrt(dx * dx + dy * dy + dz * dz)
            sun = max(0, (x * dx + y * dy + z * dz) / far + 0.1) ** 0.9 * 1.3 / (0.5 + far * far * 0.75)
            sky = max(0, -0.48 * x + 0.67 * y + 0.57 * z) ** 1.2 * 0.62
            u, v = x * ct + y * st, y * ct - x * st                      # tilted axis
            lat = math.asin(max(-1, min(1, v))); lon = math.atan2(z, u) + t * 0.6
            tile = (math.floor(lat / (math.pi / 6)) + math.floor(lon / (math.pi / 6))) % 2     # squares, so you see it turn
            p = min(1, (0.07 + sun + sky) * (1 if tile else 0.3))
            ch, s = RAMP[min(len(RAMP) - 1, int(p * len(RAMP)))], min(31, int(p * 32))
        if s is not None and s != last[r]: rows[r].append(SHADE[s]); last[r] = s
        rows[r].append(ch)
    return ["".join(l) + "\x1b[0m" for l in rows]

def main():
    args = sys.argv[1:]; cols, lines = shutil.get_terminal_size(); beside = cols >= W + 54; shift = W + 3 if beside else 1
    info = subprocess.run(["fastfetch", "--logo", "none", "--pipe", "false"], capture_output=True, text=True).stdout.rstrip("\n").split("\n")
    info = [re.sub(r"\x1b\[(\d+)G", lambda m: "\x1b[%dG" % (int(m[1]) + shift), l) for l in info]
    top = max(0, (len(info) - H) // 2) if beside else 0; start = time.monotonic(); art = frame(0); out = []
    for i in range(max(top + H, len(info)) if beside else H):
        out.append((art[i - top] if 0 <= i - top < H else "") + ("\x1b[%dG" % (shift + 1) + info[i] if beside and i < len(info) else ""))
    if not beside: out += [" " + l for l in info]
    print("\n".join(out), flush=True)
    total = len(out); secs = next((float(a) for a in args if a.replace(".", "").isdigit()), 20)
    if "--still" in args or not (sys.stdin.isatty() and sys.stdout.isatty()) or total + 1 > lines: return
    fd = sys.stdin.fileno(); old = termios.tcgetattr(fd); rest = total - top - H
    t = secs
    try:
        tty.setcbreak(fd, termios.TCSANOW); sys.stdout.write("\x1b[?25l")
        while (t := time.monotonic() - start) < secs and shutil.get_terminal_size() == (cols, lines):
            if select.select([fd], [], [], 0.045)[0]: break             # a key waits; it is left for the shell
            sys.stdout.write("\x1b[?2026h\x1b[%dA" % (total - top) + "\n".join("\r" + l for l in frame(t)) + "\n" + ("\x1b[%dB" % rest if rest else "") + "\r\x1b[?2026l"); sys.stdout.flush()
    except KeyboardInterrupt: pass
    finally:
        sys.stdout.write("\x1b[?25h"); sys.stdout.flush(); termios.tcsetattr(fd, termios.TCSANOW, old)
    if t < secs and shutil.get_terminal_size() != (cols, lines):   # the window changed its size, which breaks the lines up: start over
        time.sleep(0.2); sys.stdout.write("\x1b[H\x1b[2J"); main()
main()
