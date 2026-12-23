#version 120
// APU Shader V3 - NORMAL - Arbres realistes + Nuit lisible

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform sampler2DShadow shadowmap;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 skyColor;
uniform vec3 fogColor;
uniform vec3 sunPosition;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 normal;
varying vec4 glcolor;
varying vec3 worldPos;
varying float fogFactor;
varying float isLeaf;
varying float isGrass;
varying float isTrunk;
varying vec3 blockColor;

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    vec4 light = texture2D(lightmap, lmcoord);

    // --- OMBRES COHERENTES ---
    vec4 shadowPos = gbufferModelViewInverse * vec4(worldPos, 1.0);
    shadowPos = shadowModelView * shadowPos;
    shadowPos = shadowProjection * shadowPos;
    shadowPos.xyz /= shadowPos.w;
    shadowPos.xyz = shadowPos.xyz * 0.5 + 0.5;

    float shadow = 1.0;
    if (shadowPos.x > 0.0 && shadowPos.x < 1.0 && shadowPos.y > 0.0 && shadowPos.y < 1.0) {
        shadow = shadow2D(shadowmap, vec3(shadowPos.xy, shadowPos.z - 0.0025)).r;
    }
    float shadowFactor = mix(1.0, shadow, 0.65);
    vec3 finalColor = color.rgb * light.rgb * shadowFactor;

    // --- ARBRES REALISTES ---
    vec3 sunDir = normalize(sunPosition);
    float sunUp = clamp(sunDir.y, 0.0, 1.0);

    // Feuilles translucides
    if (isLeaf > 0.5) {
        float translucency = clamp(dot(normal, sunDir) * -0.5 + 0.5, 0.0, 1.0);
        finalColor = finalColor * vec3(0.85, 1.10, 0.75);
        finalColor += vec3(0.25, 0.45, 0.10) * translucency * sunUp * light.y;
        finalColor *= (0.85 + 0.30 * shadowFactor);
    }

    // Tronc plus sombre, plus de relief
    if (isTrunk > 0.5) {
        finalColor = finalColor * vec3(0.82, 0.78, 0.75);
        finalColor *= (0.75 + 0.45 * shadowFactor);
        float trunkLight = clamp(dot(normal, sunDir), 0.0, 1.0);
        finalColor += vec3(0.12, 0.08, 0.04) * trunkLight * sunUp;
    }

    // Herbe plus vive
    if (isGrass > 0.5) {
        finalColor = finalColor * vec3(0.95, 1.18, 0.85);
        finalColor += vec3(0.10, 0.18, 0.05) * light.y * sunUp;
    }

    // Torches chaudes
    float torchLight = lmcoord.x;
    finalColor = mix(finalColor, finalColor * vec3(1.15, 0.95, 0.70), torchLight * 0.35);

    // --- NUIT LISIBLE ---
    float isNight = 1.0 - clamp(skyColor.g * 2.0, 0.0, 1.0);
    finalColor *= (1.0 - isNight * 0.42);
    finalColor += vec3(0.07, 0.09, 0.20) * isNight * (1.0 - torchLight);
    finalColor += vec3(0.35, 0.20, 0.05) * torchLight * isNight * 0.6;

    // Brouillard leger
    vec3 fogCol = mix(fogColor, vec3(0.03, 0.04, 0.12), isNight * 0.8);
    finalColor = mix(finalColor, fogCol, fogFactor * fogFactor * 0.55);

    gl_FragColor = vec4(finalColor, color.a);
    if (gl_FragColor.a < 0.1) discard;
}
