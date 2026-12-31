#version 300 es
// Settings, Easier to use, Colours: green
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;
void main() { vec4 c = texture(tex, v_texcoord); fragColor = vec4(clamp(mat3(1.43662,0.00000,-0.18424,-0.63140,1.00000,0.18631,0.19478,0.00000,0.99793) * c.rgb, 0.0, 1.0), c.a); }
