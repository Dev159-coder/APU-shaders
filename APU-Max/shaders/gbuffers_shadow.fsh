#version 120
uniform sampler2D texture;
varying vec2 texcoord;
varying vec4 glcolor;
void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    if (color.a < 0.5) discard;
    gl_FragData[0] = vec4(color.rgb, 1.0);
}
