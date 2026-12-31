#version 440
// Dot wallpaper. Rebuild after a change: qsb --glsl "300 es,330" -o wall.frag.qsb wall.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float dots;     // dot size, 1 = normal
    float hills;    // 1 = hills, 0 = flat grid
    float rise;     // 0 to 1 while the hills come up after login
    float hover;    // 0 to 1, pointer is on the desktop
    float ring;     // seconds since the last click
    vec2 size;
    vec2 mouse;
    vec2 drop;      // where that click was
    vec4 hole;      // left, top, right, bottom of the clock
    vec4 accent;
    vec4 ground;    // the colour behind the dots
    vec4 ink;       // the colour of words, the greys lie between the two
};
vec3 grey(float k) { return mix(ground.rgb, ink.rgb, k); }
const float P = 14.0;
// One dot per column is lit; it hands over softly to the next while the hill moves.
float edge(float d) { return smoothstep(0.35, 0.65, 1.0 - abs(d - 0.5)); }
void main() {
    vec2 px = qt_TexCoord0 * size, cell = floor(px / P), c = (cell + 0.5) * P;
    float ny = ceil(size.y / P), u = cell.x / ceil(size.x / P), y = cell.y, t = time;
    vec3 acc = accent.rgb, col = grey(0.10);
    float r = 1.1;
    if (hills > 0.5) {
        float low = (1.0 - rise) * ny * 0.6;
        float a = ny * (0.62 + 0.13 * sin(u * 5.1 + 0.6 + t * 0.11) + 0.07 * sin(u * 11.3 + 2.1 - t * 0.17)) + low;
        float b = ny * (0.47 + 0.10 * sin(u * 3.7 + 3.4 - t * 0.07) + 0.05 * sin(u * 9.1 + t * 0.12)) + low * 1.5;
        float da = y - a, db = y - b;
        if (db >= 0.5) { r = max(1.1, 2.4 - db * 0.13); col = grey(0.115); }
        float e = edge(db); r = mix(r, 2.6, e); col = mix(col, grey(0.39), e);
        if (da >= 0.5) { r = max(1.1, 4.0 - da * 0.16); col = grey(0.148); }
        e = edge(da); r = mix(r, 4.2, e); col = mix(col, acc, e);
    } else r += 0.9 * smoothstep(0.75, 1.0, sin(u * 6.0 + y * 0.12 - t * 0.5)) * step(0.001, t);
    float m = hover * exp(-pow(distance(c, mouse) / 85.0, 2.0));
    float w = exp(-pow((distance(c, drop) - ring * 520.0) / 34.0, 2.0)) * max(0.0, 1.0 - ring / 1.6);
    float glow = clamp(m * 0.8 + w, 0.0, 1.0);
    r = min(6.2, r + glow * 2.6); col = mix(col, acc, glow * 0.85);
    r *= dots;
    if (c.x > hole.x && c.x < hole.z && c.y > hole.y && c.y < hole.w) r = 0.0;
    float k = r > 0.0 ? 1.0 - smoothstep(r - 0.6, r + 0.6, distance(px, c)) : 0.0;
    fragColor = vec4(col * k, k) * qt_Opacity;
}
