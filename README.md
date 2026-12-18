# Shoreline

An aerial shoreline drawn entirely in ASCII characters: a slow, endless, top-down shot of the sea meeting the sand. It runs as a macOS **screen saver** and as a **live desktop wallpaper** that uses very little CPU.

![Shoreline](wallpaper/Shoreline-still.png)

Dark teal sea fills the top-left of the screen. A band of foam runs diagonally through the middle, and dotted amber sand fills the bottom-right. Waves come in roughly every 26 seconds, each reaching a slightly different distance up the beach. As they pull back they leave foam and darker wet sand. Every so often something passes through:

- **A small boat** crossing open water, leaving a V-shaped wake behind it.
- **A manta ray** gliding under the surface as a dark silhouette.
- **Cloud shadows** drifting slowly across sea and sand.

Everything is generated in code with simplex noise. There are no images or video, and it never repeats exactly.

Inspired by [an ASCII shoreline reel](https://www.instagram.com/reel/DhFWFbMz2Wg/). The reel never shows its generator code, so this is a from-scratch version.

## What's in the repo

| Path | What it is |
| --- | --- |
| `index.html` | The whole animation: one self-contained HTML/JS file drawn on a canvas. Open it in any browser. |
| `saver/` | `ShorelineView.swift`, a `ScreenSaverView` that hosts the page in a `WKWebView`, plus its `Info.plist` and thumbnails. |
| `wallpaper/` | `main.swift`, a menu-bar app that puts the animation behind your desktop icons on every display, plus `Info.plist` and a high-resolution still. |
| `build.sh` | Compiles both bundles with `swiftc` and ad-hoc signs them. No Xcode project is needed. |

## Build and install

You need macOS 13 or later on Apple silicon, and the Xcode command-line tools (`xcode-select --install`).

```sh
./build.sh            # builds build/Shoreline.saver and build/Shoreline Wallpaper.app
./build.sh install    # also copies them to ~/Library/Screen Savers and ~/Applications
```

Then:

- **Screen saver:** open System Settings → Screen Saver and choose **Shoreline**.
- **Wallpaper:** open `~/Applications/Shoreline Wallpaper.app`. A 🌊 icon appears in the menu bar.
- **Lock screen:** macOS can't use a live wallpaper there. Set `wallpaper/Shoreline-still.png` as your wallpaper in System Settings → Wallpaper.

## The wallpaper app

The wallpaper is built to stay out of the way:

- It runs at 20 fps by default, using a lighter rendering path (the glow is blurred on a small grid in JS instead of with a CSS filter).
- It pauses completely, freezing on the current frame at 0% CPU, when:
  - the desktop is covered by windows,
  - the screen is locked, asleep, or showing the screen saver,
  - you pause it from the menu, or
  - optionally, whenever the desktop isn't the active app (Finder isn't frontmost). This is off by default; turn on **Animate Only When Desktop Is Active** in the menu.
- Menu-bar options: Pause/Resume, **Animate Only When Desktop Is Active**, Frame Rate (15 / 20 / 30), **Open at Login**, Quit.

You can also set Open at Login from the terminal:

```sh
~/Applications/Shoreline\ Wallpaper.app/Contents/MacOS/ShorelineWallpaper --login on   # or off
```

## Playing with it in a browser

Open `index.html` directly. URL parameters:

| Parameter | Effect |
| --- | --- |
| `fps=30` | Frame-rate cap (default 60, or 20 with `lite`) |
| `lite=1` | Lighter rendering path used by the wallpaper |
| `cell=12` | Character cell size in CSS pixels |
| `speed=2` | Time multiplier |
| `boat=1`, `ray=1` | Bring the boat or the manta ray in right away |
| `clouds=0` | Turn off cloud shadows |
| `still=27` | Render a single frame at t = 27 s and stop |
| `hud=1` | Show frame time and what's on screen |

For example: `index.html?boat=1&ray=1&hud=1`.

## How it works

- **Shore coordinates.** Every character cell is mapped to *s* (distance along the shore) and *d* (distance across it, positive toward land). The shoreline is a noisy diagonal from bottom-left to top-right.
- **Waves.** Three overlapping waves, each with a run-up distance picked at random every cycle. Foam is domain-warped fractal noise mapped onto ` .:~+ox08@`. Behind a retreating wave, foam residue and a band of wet sand slowly fade.
- **Rendering.** Glyphs are pre-drawn into an atlas, one row per brightness level of each palette (water, sand, dusk), and stamped with `drawImage`. A one-pixel-per-cell glow layer is blurred and laid over the top.
- **Speed.** Anything that depends only on *s* (shore wiggle, wave edges) is computed into 1024-entry lookup tables each frame, which halved the frame time.
- **Visitors.** The boat's wake follows the Kelvin angle (about 19.5°), with a churned centre line and ripples across it. The manta ray is a signed-distance shape with a slate-coloured edge. Cloud shadows are low-resolution noise, smoothly interpolated, that dims both brightness and glow.
