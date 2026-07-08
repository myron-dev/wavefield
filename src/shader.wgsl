struct Uniforms {
    time: f32,
    width: f32,
    height: f32,
    _padding: f32,
};

@group(0) @binding(0)
var<uniform> uniforms: Uniforms;

// Fullscreen triangle: three vertices whose clip-space positions overshoot
// the screen on purpose so the triangle fully covers it. No vertex buffer
// or geometry needed - this is the standard trick for full-screen effects.
@vertex
fn vs_main(@builtin(vertex_index) vertex_index: u32) -> @builtin(position) vec4<f32> {
    var positions = array<vec2<f32>, 3>(
        vec2<f32>(-1.0, -1.0),
        vec2<f32>( 3.0, -1.0),
        vec2<f32>(-1.0,  3.0),
    );
    return vec4<f32>(positions[vertex_index], 0.0, 1.0);
}

@fragment
fn fs_main(@builtin(position) frag_coord: vec4<f32>) -> @location(0) vec4<f32> {
    // This is the exact math from the very first version of this project -
    // the CPU pixel loop, just moved onto the GPU (frag_coord gives the same
    // x/y pixel position the CPU loop used to iterate over).
    let cx = uniforms.width * 0.5;
    let cy = uniforms.height * 0.5;

    let x = frag_coord.x;
    let y = frag_coord.y;

    let dx = x - cx;
    let dy = y - cy;

    let distance = sqrt(dx * dx + dy * dy);

    let r_wave = sin(distance * 0.03 - uniforms.time * 4.0);
    let g_wave = cos(x * 0.05 + uniforms.time * 2.1);
    let b_wave = sin((dx + dy) * 0.015 - uniforms.time * 1.7);

    let master_energy = (r_wave + g_wave + b_wave) / 3.0;

    // Same formulas as the original CPU version, expressed as normalized
    // 0..1 floats instead of 0..255 bytes: dividing a u8 byte value by 255
    // cancels the "* 255.0" scaling exactly, and clamp() replaces the
    // saturating `as u8` cast. The green channel keeps its original 200-based
    // scale (the source scaled green to a max of 200/255, not 255/255).
    let r = clamp(master_energy * 0.3 + 0.8, 0.0, 1.0);
    let g = clamp((master_energy * 0.25 + 0.6) * (200.0 / 255.0), 0.0, 1.0);
    let b = clamp(master_energy * 0.1 + 0.9, 0.0, 1.0);

    return vec4<f32>(r, g, b, 1.0);
}
