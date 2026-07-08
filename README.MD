# Wavefield

A tiny Rust playground that renders an animated, resolution-independent wave field entirely on the GPU — a single fullscreen fragment shader, driven by [`wgpu`](https://github.com/gfx-rs/wgpu) and [`winit`](https://github.com/rust-windowing/winit), with no rendering engine in between.

![Screenshot](wavefield.png)

## What it does

Every frame:
- A tiny uniform buffer (current time + window resolution) is uploaded to the GPU.
- A vertex shader draws a single triangle sized to cover the whole screen — the classic "fullscreen triangle" trick, so no vertex buffer or mesh is needed.
- A fragment shader evaluates a small wave equation for every pixel — combining the pixel's distance from the window's center with a couple of sine/cosine terms that shift over time — and turns the result into a color.
- The current FPS is shown live in the window title bar.

The pattern is normalized against the window's shorter side, so it keeps the same look and scale whether the window is small or large, square or widescreen.

Everything is computed on the GPU per-pixel, in parallel — there's no CPU-side pixel buffer or per-frame texture upload.

## Requirements

- Rust (stable, recent toolchain — install via [rustup](https://rustup.rs))
- A GPU/driver combination supported by `wgpu` (Vulkan, Metal, DX12, or GL)

## Building & running

```bash
git clone https://github.com/myron-dev/wavefield.git
cd wavefield
cargo run --release
```

## Project layout

```
src/
  main.rs      # window setup, event loop, wgpu pipeline setup, FPS counter
  shader.wgsl  # the actual wave-field math, runs per-pixel on the GPU
```

## Roadmap / ideas for contributors

- [ ] Expose wave parameters (speed, frequency, palette) via keyboard input or a small UI
- [ ] Add an on-screen FPS overlay (e.g. via [`glyphon`](https://github.com/grovesNL/glyphon)) instead of the window title bar
- [ ] Experiment with alternate patterns (domain-warped noise, rings, etc.) as a shader variant

Issues and PRs are welcome — this is meant to be a small, approachable codebase to learn `wgpu`/WGSL from or fork into something weirder.

## License

Licensed under the [MIT License](LICENSE) — Copyright (c) 2026 Myron-dev.
