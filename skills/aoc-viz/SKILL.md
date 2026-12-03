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
3. Build viz/<day>/viz.html with Three.js that plays states.json:
   - near-black background, UnrealBloomPass glow on active elements
   - eased movement between states, never teleporting
   - fading trails behind anything that moves
   - small particle burst on key events (hit, match, answer found)
   - camera follows the action, then pulls back to a final wide shot
   - palette: AoC green (#00cc00) and gold (#ffff66), one accent color
   - puzzle title and running answer in a monospace font, corner placed
4. Capture with Playwright at 1080x1080, 60fps, using deterministic
   time stepping (advance a fixed dt per frame, not real time).
5. Stitch with ffmpeg to viz/<day>/<day>.mp4, h264, ~15 seconds,
   hold the final frame 2 seconds.
6. Open the first, middle, and last frames, check that glow isn't
   blown out, text is readable, and nothing is clipped. Fix and
   re-render if needed.

## Style notes

My running preferences. Apply these on top of the steps above.

- Reference look: top r/adventofcode Visualization posts of 2025 (Day 4
  dot-grid, Day 6 boxed terminal, Day 8 Blender junction boxes).
- The data is the hero. Show the whole puzzle at full scale; the
  structure of the input should read as the picture.
- Calm by default: idle elements dim gray, active ones lit in green or
  gold, one red/accent for the single thing that matters this step.
- Effects serve the algorithm. Bloom, particles and camera moves only
  where they show something; never decoration.
- Title reads "Advent of Code <year>, Day <n> Part <p>" in a thin box or
  bar; running total and the current step's arithmetic in the corner.
- Prefer the real input when its scale is the point (example is often
  too small to look like anything). Never commit the raw input file.
