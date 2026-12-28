#version 120
uniform vec3 skyColor;
uniform vec3 sunPosition;
uniform vec3 moonPosition;
uniform float frameTimeCounter;
varying vec3 worldPos;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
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
        float projection = dir.y + 0.4;
        projection = (projection < 0.0 ? -1.0 : 1.0) * max(abs(projection), 0.05);
        vec2 uv = dir.xz / projection * 45.0;
        float starSeed = hash(floor(uv));
        float star = step(0.997, starSeed);
        float twinkle = 0.6 + 0.4 * sin(frameTimeCounter * 2.0 + starSeed * 20.0);
        vec3 starColor = mix(vec3(1.0, 0.9, 0.7), vec3(0.7, 0.85, 1.0), starSeed);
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
        float nebula = 0.5 + 0.5 * sin(dot(dir.xz, vec2(16.0, 11.0)) + frameTimeCounter * 0.02);
        col += vec3(0.9, 0.35, 0.65) * milky * nebula * 0.45;
        col += vec3(0.2, 0.5, 0.9) * milky * (1.0 - nebula) * 0.45;

        // Aurores MAX
        float auroraBand = exp(-pow(abs(dir.y - 0.45) * 3.0, 2.0));
        float auroraWave = 0.5 + 0.5 * sin(dir.x * 15.0 + dir.y * 12.0 + frameTimeCounter * 0.15);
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
        vec3 moonCol = vec3(0.95, 0.96, 1.0);
        col += moonCol * moonCore * 1.3;
        col += vec3(0.65, 0.80, 1.0) * moonHalo;
        col += vec3(0.35, 0.45, 0.95) * moonOuter;
    }

    gl_FragColor = vec4(col, 1.0);
}
