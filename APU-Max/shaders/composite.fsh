#version 120
uniform sampler2D colortex0;
uniform vec3 skyColor;
uniform float frameTimeCounter;
varying vec2 texcoord;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;
    color = pow(color, vec3(0.98));

    float isNight = 1.0 - clamp(skyColor.g * 2.0, 0.0, 1.0);

    // Nuit : on remonte les noirs pour toujours voir
    color = mix(color, color * 1.25 + vec3(0.015, 0.02, 0.04), isNight * 0.5);

    // LUCIOLES x2 - MAX
    if (isNight > 0.5) {
        vec2 grid = texcoord * vec2(32.0, 18.0);
        vec2 cell = floor(grid);
        vec2 f = fract(grid);
        float h = hash(cell + floor(frameTimeCounter * 0.5));
        vec2 pos = vec2(0.5 + 0.25 * sin(frameTimeCounter * 0.7 + h * 20.0), 0.5 + 0.25 * cos(frameTimeCounter * 0.5 + h * 15.0));
        float d = distance(f, pos);
        float firefly = exp(-d * 18.0) * step(0.75, h);
        float blink = 0.5 + 0.5 * sin(frameTimeCounter * 3.0 + h * 30.0);
        color += vec3(0.9, 1.0, 0.3) * firefly * blink * 1.8;
    }

    gl_FragColor = vec4(color, 1.0);
}
