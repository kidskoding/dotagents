"""Terminal frames -> asciinema cast -> agg -> mp4 + gif, in Catppuccin Macchiato.

A day's scene draws on a Screen (a grid of character cells with truecolor
foreground/background), calls cast.frame(screen) once per frame, and the Cast
writes only the cells that changed. Timestamps are exact multiples of 1/FPS, so
output never depends on machine speed.

    python term.py render <day.cast> <day.mp4> <gif_start_seconds>
"""
import json
import math
import os
import shutil
import subprocess
import sys
from pathlib import Path

FPS = 30  # agg goes through GIF, whose 10 ms delay steps make 30 fps the clean ceiling
FONT_FAMILY = "JetBrainsMono Nerd Font Mono"
FONT_DIRS = ["/etc/profiles/per-user/" + os.environ.get("USER", ""), str(Path.home() / ".nix-profile")]
OUT_W, OUT_H = 1920, 1080

# Catppuccin Macchiato
P = {
    "base": "#24273a", "mantle": "#1e2030", "crust": "#181926",
    "surface0": "#363a4f", "surface1": "#494d64", "surface2": "#5b6078",
    "overlay0": "#6e738d", "overlay1": "#8087a2", "overlay2": "#939ab7",
    "subtext0": "#a5adcb", "subtext1": "#b8c0e0", "text": "#cad3f5",
    "lavender": "#b7bdf8", "blue": "#8aadf4", "sapphire": "#7dc4e4", "sky": "#91d7e3",
    "teal": "#8bd5ca", "green": "#a6da95", "yellow": "#eed49f", "peach": "#f5a97f",
    "maroon": "#ee99a0", "red": "#ed8796", "mauve": "#c6a0f6", "pink": "#f5bde6",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (1, 3, 5)) for k, v in P.items()}
AGG_THEME = ",".join(P[k][1:] for k in (
    "base", "text", "surface1", "red", "green", "yellow", "blue", "pink", "teal", "subtext1",
    "surface2", "red", "green", "yellow", "blue", "pink", "teal", "subtext0"))


def mix(a, b, t):
    """Blend two colors (names or rgb tuples); t=0 gives a, t=1 gives b."""
    a, b = (RGB[a] if isinstance(a, str) else a), (RGB[b] if isinstance(b, str) else b)
    t = max(0.0, min(1.0, t))
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def rgb(c):
    return RGB[c] if isinstance(c, str) else c


class Screen:
    def __init__(self, cols, rows):
        self.cols, self.rows = cols, rows
        self.clear()

    def clear(self):
        self.ch = [[" "] * self.cols for _ in range(self.rows)]
        self.fg = [[RGB["text"]] * self.cols for _ in range(self.rows)]
        self.bg = [[None] * self.cols for _ in range(self.rows)]

    def put(self, x, y, text, fg="text", bg=None):
        if not 0 <= y < self.rows:
            return
        f, b = rgb(fg), (rgb(bg) if bg is not None else None)
        for i, c in enumerate(text):
            if 0 <= x + i < self.cols:
                self.ch[y][x + i], self.fg[y][x + i], self.bg[y][x + i] = c, f, b

    def box(self, x, y, w, h, fg="surface2"):
        self.put(x, y, "╭" + "─" * (w - 2) + "╮", fg)
        for r in range(1, h - 1):
            self.put(x, y + r, "│", fg)
            self.put(x + w - 1, y + r, "│", fg)
        self.put(x, y + h - 1, "╰" + "─" * (w - 2) + "╯", fg)

    def dim(self, t, keep=lambda x, y: False):
        """Fade every cell toward the background by t, except cells keep() selects."""
        for y in range(self.rows):
            for x in range(self.cols):
                if not keep(x, y):
                    self.fg[y][x] = mix(self.fg[y][x], "base", t)
                    if self.bg[y][x] is not None:
                        self.bg[y][x] = mix(self.bg[y][x], "base", t)


def panel(s, x, y, w, h, fg="surface2", title=None, status=None):
    """A rounded box with a title set into its top border and a status line in its bottom border."""
    s.box(x, y, w, h, fg)
    if title:
        s.put(x + 2, y, f" {title} ", "text")
    if status:
        s.put(x + 2, y + h - 1, f" {status} "[: w - 4], "subtext0")


def divider(s, x, y, w, label=None, fg="surface2"):
    s.put(x, y, "├" + "─" * (w - 2) + "┤", fg)
    if label:
        s.put(x + 2, y, f" {label} ", "subtext0")


STAR = ["    █    ", "   ███   ", "█████████", "  █████  ", " ██   ██ "]


def big_star(s, x, y, fg):
    for r, line in enumerate(STAR):
        for c, ch in enumerate(line):
            if ch != " ":
                s.put(x + c, y + r, ch, fg)


class Cast:
    def __init__(self, path, cols, rows, title=""):
        self.f = open(path, "w")
        self.f.write(json.dumps({"version": 2, "width": cols, "height": rows, "title": title,
                                 "env": {"TERM": "xterm-256color"}}) + "\n")
        self.prev = None
        self.n = 0

    def frame(self, s: Screen):
        out, sgr = [], None
        for y in range(s.rows):
            x = 0
            while x < s.cols:
                cell = (s.ch[y][x], s.fg[y][x], s.bg[y][x])
                if self.prev is not None and self.prev[y][x] == cell:
                    x += 1
                    continue
                out.append(f"\x1b[{y + 1};{x + 1}H")
                while x < s.cols:
                    cell = (s.ch[y][x], s.fg[y][x], s.bg[y][x])
                    if self.prev is not None and self.prev[y][x] == cell:
                        break
                    want = (cell[1], cell[2])
                    if want != sgr:
                        f, b = want
                        bg = f"48;2;{b[0]};{b[1]};{b[2]}" if b else "49"
                        out.append(f"\x1b[0;38;2;{f[0]};{f[1]};{f[2]};{bg}m")
                        sgr = want
                    out.append(cell[0])
                    x += 1
        if self.prev is None:
            out.insert(0, "\x1b[?25l\x1b[2J")  # hide cursor, clear
        self.prev = [[(s.ch[y][x], s.fg[y][x], s.bg[y][x]) for x in range(s.cols)] for y in range(s.rows)]
        if out:
            self.f.write(json.dumps([round(self.n / FPS, 4), "o", "".join(out)]) + "\n")
        self.n += 1

    def close(self):
        # an empty event pins the cast's length so trailing still frames are kept
        self.f.write(json.dumps([round(self.n / FPS, 4), "o", ""]) + "\n")
        self.f.close()
        return self.n


def render(cast, mp4, gif_start, gif_seconds=6, hold=2):
    cast, mp4 = Path(cast), Path(mp4)
    header = json.loads(cast.open().readline())
    cols = header["width"]
    font_size = math.ceil(OUT_W / (cols * 0.6))
    raw = mp4.with_suffix(".full.gif")
    font_dirs = [a for d in FONT_DIRS for a in ("--font-dir", d) if Path(d).exists()]
    subprocess.run(["agg", "--theme", AGG_THEME, "--font-family", FONT_FAMILY, *font_dirs,
                    "--font-size", str(font_size), "--line-height", "1.4", "--fps-cap", str(FPS),
                    "--idle-time-limit", "3600", "--last-frame-duration", str(hold), "--no-loop",
                    str(cast), str(raw)], check=True)
    base = P["base"][1:]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw),
                    "-vf", f"fps={FPS},scale={OUT_W}:{OUT_H}:force_original_aspect_ratio=decrease:flags=lanczos,"
                           f"pad={OUT_W}:{OUT_H}:(ow-iw)/2:(oh-ih)/2:color=0x{base}",
                    "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "24", "-preset", "slow",
                    "-tune", "animation", "-movflags", "+faststart",
                    # players show the file name when a video has no title
                    "-map_metadata", "-1", "-metadata", f"title={header.get('title', '')}", str(mp4)], check=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", str(gif_start), "-t", str(gif_seconds), "-i", str(mp4),
                    "-vf", "fps=12,scale=480:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=48:stats_mode=diff[p];"
                           "[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle",
                    str(mp4.with_suffix(".gif"))], check=True)
    raw.unlink()


if __name__ == "__main__":
    if len(sys.argv) >= 4 and sys.argv[1] == "render":
        if not shutil.which("agg"):
            sys.exit("agg not found: run inside `nix shell nixpkgs#asciinema-agg`")
        render(sys.argv[2], sys.argv[3], float(sys.argv[4]) if len(sys.argv) > 4 else 0)
    else:
        sys.exit(__doc__)
