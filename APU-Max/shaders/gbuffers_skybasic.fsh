#version 120
uniform vec3 skyColor;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform float frameTimeCounter;
varying vec3 worldPos;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void main() {
    vec3 dir = normalize(worldPos);
    vec3 sunDir = normalize(sunPosition);
    vec3 moonDir = normalize(moonPosition);
    vec3 col = skyColor;
    float sunDist = distance(dir, sunDir);
    float moonDist = distance(dir, moonDir);

    float isDay = clamp(skyColor.g * 2.0, 0.0, 1.0);
    float isNight = 1.0 - isDay;

    // --- JOUR : BEAU SOLEIL ---
    if (isDay > 0.3) {
        col = mix(vec3(0.45, 0.70, 1.0), vec3(0.78, 0.90, 1.0), 1.0 - clamp(dir.y, 0.0, 1.0));
        col = mix(col, skyColor, 0.35);
        float sunCore = 1.0 - smoothstep(0.0, 0.045, sunDist);
        float sunGlow = exp(-sunDist * 8.0) * 0.9;
        float sunHalo = exp(-sunDist * 2.5) * 0.35;
        col += vec3(1.0, 0.98, 0.85) * sunCore * 2.2;
        col += vec3(1.0, 0.80, 0.40) * sunGlow;
        col += vec3(1.0, 0.65, 0.25) * sunHalo;
    }

    // --- NUIT : LE SHOW MAX ---
    if (isNight > 0.5) {
        col = mix(col, vec3(0.03, 0.04, 0.12), 0.85);

        // Etoiles
        vec2 uv = dir.xz / (dir.y + 0.4) * 45.0;
        float star = step(0.997, hash(floor(uv)));
        float twinkle = 0.6 + 0.4 * sin(frameTimeCounter * 2.0 + hash(floor(uv)) * 20.0);
        vec3 starColor = mix(vec3(1.0, 0.9, 0.7), vec3(0.7, 0.85, 1.0), hash(floor(uv)));
        col += vec3(star * twinkle * 1.0);
        col += starColor * star * twinkle * 0.4;

        // Etoile filante
        float shootTime = mod(frameTimeCounter * 0.08, 1.0);
        vec2 shootUV = dir.xz * 2.0 - vec2(shootTime * 4.0, shootTime * 1.5);
        float shoot = exp(-pow(abs(shootUV.y - 0.5) * 20.0, 2.0)) * exp(-pow(abs(shootUV.x) * 2.0, 2.0));
        shoot *= step(0.85, fract(shootTime * 7.0));
        col += vec3(1.0, 1.0, 0.9) * shoot * 1.5;

        // Voie lactee + nebuleuse MAX
        float milky = exp(-pow(abs(dir.x * 0.6 + dir.y * 0.8 - 0.1) * 3.0, 2.0));
        col += vec3(0.35, 0.20, 0.60) * milky * 1.10;
        col += vec3(0.9, 0.35, 0.65) * milky * noise(dir.xz * 3.0 + frameTimeCounter * 0.02) * 0.45;
        col += vec3(0.2, 0.5, 0.9) * milky * noise(dir.xz * 5.0 - frameTimeCounter * 0.01) * 0.45;

        // Aurores MAX
        float auroraBand = exp(-pow(abs(dir.y - 0.45) * 3.0, 2.0));
        float auroraWave = noise(vec2(dir.x * 3.0 + frameTimeCounter * 0.15, dir.y * 8.0));
        float aurora = auroraBand * smoothstep(0.35, 0.85, auroraWave);
        col += vec3(0.1, 1.0, 0.5) * aurora * 0.85;
        col += vec3(0.6, 0.2, 1.0) * aurora * 0.50;

        // Trou noir
        vec3 blackHoleDir = normalize(vec3(0.35, 0.55, -0.6));
        float distBH = distance(dir, blackHoleDir);
        float ring = smoothstep(0.045, 0.055, distBH) * (1.0 - smoothstep(0.07, 0.09, distBH));
        float hole = 1.0 - smoothstep(0.05, 0.055, distBH);
        col = mix(col, vec3(0.0, 0.0, 0.0), hole);
        col += vec3(1.0, 0.55, 0.15) * ring * 1.4;
        col += vec3(0.6, 0.2, 0.8) * ring * 0.4;

        // Lune
        float moonCore = 1.0 - smoothstep(0.0, 0.075, moonDist);
        float moonHalo = exp(-moonDist * 6.0) * 0.6;
        float moonOuter = exp(-moonDist * 2.0) * 0.18;
        vec2 moonUV = dir.xy * 20.0;
        float crater = noise(moonUV * 4.0) * 0.25 + noise(moonUV * 9.0) * 0.12;
        vec3 moonCol = vec3(0.95, 0.96, 1.0) - crater * vec3(0.25, 0.25, 0.28);
        col += moonCol * moonCore * 1.3;
        col += vec3(0.65, 0.80, 1.0) * moonHalo;
        col += vec3(0.35, 0.45, 0.95) * moonOuter;
    }

    gl_FragColor = vec4(col, 1.0);
}
