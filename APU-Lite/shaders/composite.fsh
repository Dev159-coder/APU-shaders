#version 120
uniform sampler2D colortex0;
uniform vec3 skyColor;
varying vec2 texcoord;

void main() {
    vec3 color = max(texture2D(colortex0, texcoord).rgb, vec3(0.0));
    color = pow(color, vec3(0.98));

    float isNight = 1.0 - clamp(skyColor.g * 2.0, 0.0, 1.0);
    color = mix(color, color * 1.25 + vec3(0.015, 0.02, 0.04), isNight * 0.5);
    gl_FragColor = vec4(color, 1.0);
}
