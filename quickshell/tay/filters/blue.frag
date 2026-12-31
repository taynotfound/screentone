#version 300 es
// Settings, Easier to use, Colours: blue
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;
void main() { vec4 c = texture(tex, v_texcoord); fragColor = vec4(clamp(mat3(0.74116,0.07510,0.00000,-0.40721,0.58523,0.00000,0.66605,0.33967,1.00000) * c.rgb, 0.0, 1.0), c.a); }
