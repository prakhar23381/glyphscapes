# Skyline

![Skyline](preview.png)

An ASCII cyberpunk Toronto at night, drawn as a grid of coloured glyphs:

- **Depth.** Five layers, from enormous hazy megastructures to dark foreground towers cropped by the top of the screen, with denser city toward downtown.
- **CN Tower.** Its LEDs cycle slowly through several colour schemes.
- **Lights over time.** Windows switch on and off slowly, the way a city does at night.
- **Traffic.** Two lanes of cars along the waterfront, with long timelapse-style light trails.
- **Atmosphere.** Smog and haze, a blurred neon glow, and an optional CRT look.

Each cell's brightness picks a glyph from a density ramp. It renders with WebGL: glyphs and colours per cell, a smooth background, and glow blurred on the GPU at cell resolution.

## URL parameters

| Parameter | Effect |
| --- | --- |
| `seed=7` | City layout (each seed gives a different city) |
| `cell=6` | Character cell size in CSS pixels |
| `speed=3` | Time multiplier (default 3) |
| `fps=24` | Frame-rate cap |
| `smog=1` | Haze strength |
| `crt=0` | Turn off the CRT effect |
| `widgets=0` | Turn off the quiet zone kept clear for desktop widgets at the top left (size set with `wz=420x600`) |
| `still=20` | Render a single frame at t = 20 s |
| `hud=1` | Show frame stats |
