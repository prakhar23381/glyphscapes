# glyphscapes

Live wallpapers drawn entirely with text characters: wide, slow scenes in which every pixel is a glyph. Each one is a single self-contained `index.html` that animates on a canvas. Open it in a browser to watch it, or use it as your Mac's desktop, screen saver and lock screen with [Backdrop](https://github.com/prakhar23381/backdrop).

## Shoreline

![Shoreline](shoreline/preview.gif)

A top-down view of a beach. Slow waves roll up the sand and drain back, leaving it wet. Now and then a massive wave floods the whole frame. A small boat leaves a wake, a manta ray glides under the surface, and cloud shadows drift over everything. *(The GIF is sped up 3× and set to show a massive wave.)*

[Still image](shoreline/preview.png) · [Details](shoreline/README.md) · [Open the page](shoreline/index.html)

## Skyline

![Skyline](skyline/preview.gif)

A cyberpunk Toronto at night. Layers of hazy towers rise toward a downtown cluster around the CN Tower, whose LEDs slowly change scheme. Windows light up and go dark over time, and cars streak along the waterfront with long light trails, reflected in the lake. It renders with WebGL, with the glow blurred on the GPU.

[Still image](skyline/preview.png) · [Details](skyline/README.md) · [Open the page](skyline/index.html)

## Ginkgo

![Ginkgo](ginkgo/preview.gif)

A ginkgo tree in autumn under a starry sky. Its crown of glowing gold letters sways and shimmers in gusts of wind, and leaves tumble down and pile up on the ground until the next gust scatters them. Now and then a meteor shower streaks across the sky. Gusts and showers are scheduled by a seeded hash, so the scene feels random but never repeats. *(The GIF is set to show a gust and a meteor shower.)*

[Still image](ginkgo/preview.png) · [Details](ginkgo/README.md) · [Open the page](ginkgo/index.html)

## Using them as wallpapers

Install [Backdrop](https://github.com/prakhar23381/backdrop) and point it at a clone of this repo (**More → Add Folder of Wallpapers…**). Every folder here then appears in its menu, and one click switches your desktop, screen saver and lock screen.

## Adding a wallpaper

1. Make a folder with an `index.html` that animates using `requestAnimationFrame`.
2. Optionally, add a `backdrop.json` to tune how Backdrop runs it (see the Backdrop README).
3. Add a `preview.gif` and `preview.png`, and a section to this README.
