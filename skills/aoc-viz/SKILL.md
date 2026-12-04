---
name: aoc-viz
description: Render an eye-catching r/adventofcode-style terminal visualization of an Advent of Code solution
disable-model-invocation: true
---

Visualize the Advent of Code solution in $ARGUMENTS.

Layout: solutions live in per-year folders in ~/uiuc/aoc (aoc22, aoc-24,
aoc-25, aoc26), one file per day (probNN or day_N) with its input in
that folder's input/. The year is the folder's two digits (aoc26 is
2026). The finished video goes to <out> = ~/uiuc/aoc/aoc-viz/aocYY/dayNN/
(always aocYY, no hyphen) with files named <name> = dayNN, e.g. Day 2 of
2026 is aoc-viz/aoc26/day02/day02.mp4. <out> holds only <name>.mp4 and
<name>.gif. Everything else (puzzle.md, src/, build/, the states file,
scene.py, the .cast, notes.md) goes in <work> =
~/uiuc/aoc/aoc-viz/work/aocYY/dayNN/, a folder git ignores. Only if I pass "part 1" or "part 2" in
the arguments, make that part alone and use <name> = dayNN_pP. Follow
aoc-viz/CLAUDE.md for the layout. The solution's folder is read-only:
never edit, build, or write anything in it.

0. If $ARGUMENTS is empty, run `aoc calendar` for the current year,
   compare two-star days against the videos in aoc-viz/, list solved
   days with no video, and ask me which to do. For the chosen day, if
   <work>/puzzle.md doesn't exist, run `aoc download --year <year> --day
   <n> --puzzle-only --puzzle-file <work>/puzzle.md`. Use my existing
   input from the year folder's input/, don't re-download it. Never run
   `aoc submit`.
1. Check that my solution is complete first: run it and confirm it
   produces answers for the parts being visualized. If a part is
   unsolved, unfinished, or crashes, stop and tell me. Never write,
   complete, fix, or hint at solution logic, and never tell me the
   answer or the approach for a part I haven't solved. The only code
   you may add to my solution file is state recording behind --viz
   (in the copy under <work>/src/, see step 2; build that copy in
   <work>/build/ to run it, never in my solution's folder).
   Then read the solution and the puzzle's example input. Identify the state
   that changes step by step, and tell me in 2-3 lines what you plan to
   draw, then proceed. Plan one video in two beats on the real input,
   no example beat (the example only helps you understand the puzzle):
   (a) part 1: open on one line of the goal, then start slow enough
       to read each step, and speed up smoothly;
   (b) part 2: faster, since the viewer already knows the picture,
       ending on the full view.
   Same layout and same scene.py for both beats; only the data and
   speed change. Aim for 25-30 s in total, like the top r/adventofcode
   posts. If part 2 can't share part 1's picture, don't make a
   second visualization: stop, tell me, and propose one layout that
   works for both. The goal is something satisfying to watch on its
   own, not a diagram that explains the code.
   First look at the shape of the real input. If it's spatial (a grid,
   map, or coordinates), the input IS the picture: draw it exactly as
   given, at full scale, and animate my algorithm on top of it. Only if
   the input has no spatial shape (lists of numbers, strings) invent a
   layout, and say in the plan that you're doing so and why that
   layout fits.
   Before drawing, decide (a) the ONE picture that fills the frame,
   (b) what visibly moves, (c) the payoff moment and what the final
   frame looks like. State all three in the plan. If the solution's
   state is just numbers or counts, turn the counts into the puzzle's
   story objects drawn in characters (stacks of crates, piles, a
   skyline) and keep the input's own characters visible as labels.
2. Copy the day's solution files into <work>/src/ fresh on every run
   (overwrite any older copy) and add a --viz driver there that dumps
   every step's state to <work>/<name>.states.json: both beats in
   order, as one timeline. Instrument only the copy; the copy's diff
   against my original is recording lines plus a swappable input path,
   nothing else. Never touch the solution folder. Build into
   <work>/build/. Never copy input files into src/; read them from the
   solution folder's input/.
   The visualization must show MY solution as written: instrument my
   existing code to record its own intermediate state (the variables
   and data structures it actually uses). Do not write a separate
   solver, do not re-solve the puzzle a different way, and do not
   "improve" my approach. If my code has a bug or a slow path, leave
   it and tell me. puzzle.md is only for context: the title, the
   rules, and the example input.
   If my solution has no step-by-step state (a closed-form formula or
   single library call), stop and offer two options: animate the
   formula's terms being computed, or animate a naive simulation
   clearly labeled "what the formula skips". I pick.
3. Design before drawing: load the tui-designer skill and use it for
   the frame, hierarchy, spacing, palette and terminal voice. Skip its
   CRT extras (scanlines, glow, flicker, curvature): they fight
   readability and the Style notes. Then write <work>/scene.py: a
   terminal scene that reads the timeline,
   draws each frame on term.py's Screen (in this skill's folder) and
   writes <work>/<name>.cast through term.py's Cast at a fixed 30 fps.
   Every frame is a monospace character grid, so the video is a real
   terminal recording. Follow the Style notes, plus:
   - layout: one terminal frame (term.py's panel) with no title drawn
     in it (the puzzle title goes only in the video's title tag), the
     beat tabs (PART 1 · PART 2) at the top right, and the status line
     inside the bottom
     border as `> what the code just did`. The picture fills the frame;
     one labelled divider (term.py's divider) may split off a strip
     where the story's result lands (a loading dock), nothing else.
   - cells sized to read at thumbnail size; if the real input is too
     big for that, aggregate rather than shrink.
   - color shows state on the input's own characters; mechanical
     motion visible without reading: drops, sweeps, fills, spreads.
   - payoff: the result elements flash, everything else dims, and the
     story finishes (the crates are loaded, the path is lit), and each
     solved part earns a gold star (term.py's big_star) in the result
     strip. Never show an answer, the example's included, or anything
     it can be read off, such as a running product
     or total. The final frame is the story's end state with both stars
     and should work as a standalone screenshot.
   - theme: Catppuccin Macchiato (term.py's palette), exact colors:
     background Base #24273a
     idle characters Surface1 #494d64 / Overlay0 #6e738d, frames and
     box drawing Surface0 #363a4f / Surface2 #5b6078
     text Text #cad3f5, secondary labels Subtext0 #a5adcb
     active cells Mauve #c6a0f6
     visited Blue #8aadf4
     results / answer found Green #a6da95
     key events Peach #f5a97f, gold stars Yellow #eed49f
     the single key character this step Red #ed8796
   - it's a terminal: mark events by changing a cell's color in place
     and keeping it, the way the top r/adventofcode terminal posts do.
     No particle bursts, sparks or lingering trails around the action.
     A cell may ease into its new color over a few frames, and
     transient highlights (a scan's cursor) clear the moment the
     decisive event happens, so only the result stays lit.
   - between beats, keep it smooth and quick: hold about half a second,
     then fade only the picture out and the next beat's picture in,
     about 0.4 s each way with ease-in-out (smoothstep), never linear.
     The frame, title, status line and result strip (train, stars)
     never fade, so the cut reads as one steady screen, not a blink.
   - pacing and readability: each beat opens with its goal in the
     status line for about 1 s (the puzzle's question in plain words).
     The first steps of part 1 are slow enough to read (about 0.4 s
     each), then speed up a little every step until the rest of the
     input flies. Never change status text faster than about 4 times a
     second, and while steps are readable, light up the element the
     status line names so text and picture point at the same place.
     When steps are faster than that, show a summary instead
     (`counting crate IDs: 1,240 / 1,999`, `max_element checks all 500
     stacks`). Fast inner loops (scans, comparisons) take about 1 s as
     a visual sweep; a pick or key event holds about 1.2 s, the payoff
     about 0.8 s, and the gap between beats stays near 2.5 s.
4. Always render 1920x1080 (16:9), and design the picture to fill a
   wide frame. Only use another size if I name one in the arguments.
   Show the whole picture in every frame; no camera moves or zooming.
   Make it big instead: size the character grid so the picture fills
   the frame edge to edge at a readable size (about 170-180 columns by
   42 rows; render pads the rest with Base). Lay the data out to use the
   full width and cut decoration before shrinking the text.
5. Render with `nix shell nixpkgs#asciinema-agg -c python
   ~/.claude/skills/aoc-viz/term.py render <work>/<name>.cast
   <out>/<name>.mp4 <gif start seconds>`. It runs agg (Catppuccin
   theme, JetBrains Mono) and ffmpeg. Timing comes from the cast's
   fixed frame times, never from how fast the machine runs. agg goes
   through GIF, so video is 30 fps.
6. The result is one <out>/<name>.mp4, h264, 1920x1080. Length as long
   as it stays interesting, usually 15-45 seconds; skip or batch steps
   to get there. The last frame holds 2 seconds. Keep it under 20 MB;
   re-encode at a lower bitrate if needed.
7. The same command writes <out>/<name>.gif, a 6-second preview from
   the start time you pass: pick the best moment. 480px wide, under
   3 MB.
8. Pull the first, middle, and last frames (ffmpeg on the mp4, or
   `agg --select`), check that text is readable and nothing is
   clipped. Fix and re-render if needed. Design review: critique the
   frames against the tui-designer checklist (dark tinted background,
   monospace, box-drawing frames, 1-3 accents, high contrast, terse
   labels) and for balance and empty space, then fix what fails.
   Thumbnail test: shrink them
   to 300px wide. If the middle one looks like gray noise, or the
   last one is mostly empty, redesign and re-render before showing me.
9. Write <work>/notes.md: each beat's timestamps, what's on screen, the
   key idea in plain English, and what made part 2 harder. Facts only,
   no post draft, no solution code.
10. Show me the diff between my original solution files and the src/
    copy, then delete <work>/src/ and <work>/build/: step 2 copies them
    fresh on every run, so nothing is lost.
11. Update aoc-viz/README.md with a gallery: one section per year, one
    row per day with the day number, puzzle title, the preview gif,
    and a link to the mp4 whose text is plain words like "watch", never
    the file name. No solution code, no answers. Run /humanizer
    on the README's prose.

## Style notes

My running preferences. Apply these on top of the steps above.

- Reference look: the top terminal visualizations on r/adventofcode
  (naclmolecule's yearly series: 2021 Day 1 ocean floor, 2023 Day 4
  scratchcards, 2024 Day 4 word search, 2026 Day 1 crane), in
  Catppuccin Macchiato instead of the AoC site colors.
- Draw the puzzle's story in ASCII art: the objects the puzzle text
  describes (a shed, a crane, boxes, a forest, a trebuchet) built from
  characters like / \ | - _ [ ] # . and box drawing. Never abstract
  tiles or a generic heatmap.
- The input's own characters are the picture: show the real numbers and
  letters in place ([57] boxes, the word-search grid) and color them by
  state. Highlight with foreground color or a cell background, the way a
  terminal would.
- Terminal only: every pixel is a monospace character cell on Base.
  No gradients, glow halos, rounded tiles, drop shadows or floating
  panels; frames and labels use box drawing (─ │ ╭ ╮ ╰ ╯ ┴).
- Mechanical motion: things move one cell at a time (a crane slides,
  a box drops, a cursor scans). Start slow so the first steps read,
  then speed up a little every step so the real input flies.
- Results live in the scene as the story's ending: mark the result
  elements in place (color, a box-drawing bracket) and show them
  arriving where the puzzle sends them, plus a gold star per solved
  part. No answers, not even the example's.
- Terminal voice: titles and labels in UPPERCASE (`LOADING DOCK`,
  `PART 1 COMPLETE`), code and commands as code, no filler words.
- Find the "aha" of the solution (the trick that makes it work) and
  build the video around making that one moment visible.
- The data is the hero. Show the whole puzzle at full scale; the
  structure of the input should read as the picture.
- Dark and quiet at the start, bright and dense by the end.
- Effects serve the algorithm: color changes on the data itself, and
  the story's objects moving (crates loading, a train filling). Show
  what the algorithm did, boldly, but never with decoration around it
  like sparks, glow or trails.
- No rapid full-screen flashing.
- aoc-viz is videos only: each day folder holds just <name>.mp4 and
  <name>.gif, plus README.md, CLAUDE.md and .gitignore at the top.
  Working files live in the repo's work/ folder, which git ignores; its
  allowlist .gitignore keeps anything else out. Never commit solution
  code.
