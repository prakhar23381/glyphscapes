# Ginkgo

A ginkgo tree in autumn, drawn entirely in ASCII characters: a glowing gold crown against a starry night, shedding leaves that drift down and pile up on the ground. It runs in any browser, and as a macOS wallpaper, screen saver and lock screen with [Backdrop](https://github.com/prakhar23381/backdrop).

![Ginkgo](preview.png)

A wide, dome-shaped crown of gold and amber letters fills the middle of the screen, with dark gaps where the branches show through. Soft cream light drifts across the top of the crown. Under it, a thick trunk flares into roots on a thin band of fallen leaves. All of it is alive:

- **Wind.** A slow breeze with gusts that sweep across the screen. The crown leans, overshoots and settles, and shimmers harder while a gust passes.
- **Falling leaves.** Leaves drop all the time, more in the wind, and each one tumbles: its glyph changes and its glow dims as it turns edge-on.
- **The ground.** Leaves pile up where they land. Strong gusts lift them and skitter them downwind, and old ones slowly fade.
- **The sky.** Stars twinkle, and now and then a meteor crosses. Sometimes a whole shower comes in, every meteor streaking the same way.

Nothing is random at run time. Gusts and meteor showers are scheduled from a hash of a seed and a time slot, and every texture comes from wrapping value noise. The scene never visibly repeats, but it costs very little to run.

Inspired by [an ASCII ginkgo reel](https://www.instagram.com/reel/DhHym9DTLFS/). The reel never shows its generator code, so this is a from-scratch version.

## Using it as a wallpaper

Ginkgo runs as a live desktop wallpaper, screen saver and lock screen through [Backdrop](https://github.com/prakhar23381/backdrop). Its `backdrop.json` tells Backdrop to run the desktop at 20 fps (`lite=1`), and to start the lock-screen recording with a gust and a meteor shower, so the loop always contains both.

## Playing with it in a browser

Open `index.html` directly. URL parameters:

| Parameter | Effect |
| --- | --- |
| `seed=7` | Tree shape and event schedule (each seed gives a different tree) |
| `lite=1` | Frame-rate cap of 20 fps, used on the desktop |
| `fps=30` | Frame-rate cap (default 60, or 20 with `lite`) |
| `cell=10` | Character cell size in CSS pixels |
| `speed=2` | Time multiplier |
| `wind=1.5` | Wind strength multiplier |
| `glow=1.5` | Bloom strength |
| `gust=1` | A strong gust arrives about 3 seconds in |
| `meteor=1` | A meteor shower starts about 2 seconds in |
| `still=47` | Render a single frame at t = 47 s |
| `hud=1` | Show frame time, cells redrawn, leaves, meteors and wind |
| `bench=300` | Time 300 frames and show the averages |

For example: `index.html?gust=1&meteor=1&hud=1`.

## How it works

- **The tree is drawn once.** A trunk, about 7 limbs and their recursive branches are generated inside a dome-shaped outline. Leaf clusters sit along the branches. All of it is drawn once into per-cell data: leaf density, shade, wood coverage and grain direction. That happens again only when the window is resized.
- **Sway.** The left, centre and right of the crown each hang on their own damped spring, at slightly different frequencies, driven by the wind at that point. Each frame, every cell reads the tree data at a position shifted by the sway, scaled by how high and how far out the cell is, plus a little flutter. Leaf density is interpolated, so the edge of the crown moves smoothly.
- **Glimmer.** Each canopy letter swaps on its own clock, which runs faster in the wind. A letter dims just before it swaps and brightens again after, so it fades rather than pops. Slow noise opens and closes the gaps in the crown and moves the cream highlights.
- **Leaves and ground.** Falling leaves are a fixed pool of 600 stored in typed arrays, so nothing is allocated while it runs. Each leaf follows a pendulum swing plus the wind, and is drawn at whole device pixels with its glow already baked in. Each ground cell keeps a count of the leaves on it.
- **Drawing.** Every cell's appearance is packed into one integer, and only the cells whose integer changed are redrawn from a pre-drawn glyph sheet. That's about 400 of 17,000 cells per frame.
- **Glow.** The glow is two tiny images instead of a full-screen blur. A halo image at one pixel per cell, blurred in JavaScript, lies over the glyphs. A bloom image at half that size, blurred wider, sits behind them. The graphics card only stretches them to screen size. Both ease toward their targets, so the light swells and fades instead of flickering.
