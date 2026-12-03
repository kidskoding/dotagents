---
name: aoc-viz
description: Render a LinkedIn-ready animation of an Advent of Code solution
disable-model-invocation: true
---

Visualize the Advent of Code solution in $ARGUMENTS.

1. Read the solution and the puzzle's example input. Identify the state
   that changes step by step, and tell me in 2-3 lines what you plan to
   draw, then proceed.
2. Add a --viz flag to the solution that dumps every step's state to
   viz/<day>/states.json. Don't change solve logic.
3. Build viz/<day>/viz.html as a terminal-style player for states.json
   (plain HTML/CSS/JS, no WebGL):
   - a grid of monospace character cells on a near-black background,
     sized so the grid fills 1080x1080 with a margin
   - idle cells dim gray; active cells AoC green (#00cc00), results gold
     (#ffff66), one accent color (red) for the key character
   - glow via CSS text-shadow on lit cells only
   - movement steps cell to cell, but colors fade over a few frames so
     it reads smooth; cells left behind keep a fading trail
   - key events (hit, match, answer found): a short burst of `* + .`
     characters around the cell that fades out
   - if the grid is bigger than the screen, the view follows the
     action, then shrinks the font to show the whole grid at the end
   - boxed title bar "Advent of Code <year>, Day <n> Part <p>" at top;
     status line at bottom with the running answer and the current
     step's arithmetic
4. Capture with Playwright at 1080x1080, 60fps, using deterministic
   time stepping (advance a fixed dt per frame, not real time).
5. Stitch with ffmpeg to viz/<day>/<day>.mp4, h264, ~15 seconds,
   hold the final frame 2 seconds.
6. Open the first, middle, and last frames, check that glow isn't
   blown out, text is readable, and nothing is clipped. Fix and
   re-render if needed.

## Style notes

My running preferences. Apply these on top of the steps above.

- Reference look: top r/adventofcode Visualization posts of 2025,
  especially the terminal ones (Day 6 boxed table, Day 9 ASCII grid,
  Day 4 dot-grid).
- The data is the hero. Show the whole puzzle at full scale; the
  structure of the input should read as the picture.
- Calm by default: idle elements dim gray, active ones lit in green or
  gold, one red/accent for the single thing that matters this step.
- Effects serve the algorithm. Glow, bursts and view moves only where
  they show something; never decoration.
- Prefer the real input when its scale is the point (example is often
  too small to look like anything). Never commit the raw input file.
