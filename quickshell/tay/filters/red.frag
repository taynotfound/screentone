#version 300 es
// Settings, Easier to use, Colours: red
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;
void main() { vec4 c = texture(tex, v_texcoord); fragColor = vec4(clamp(mat3(1.00000,0.47890,0.59728,0.00000,0.47691,-0.68869,0.00000,0.04419,1.09141) * c.rgb, 0.0, 1.0), c.a); }
