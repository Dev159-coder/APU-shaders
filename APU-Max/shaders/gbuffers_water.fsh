#version 120
uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec3 skyColor;
uniform vec3 fogColor;
uniform float frameTimeCounter;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 normal;
varying vec4 glcolor;
varying vec3 worldPos;
varying vec3 viewPos;
varying float fogFactor;

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    vec4 light = texture2D(lightmap, lmcoord);

    float wave = sin(worldPos.x * 2.0 + frameTimeCounter * 1.2) * sin(worldPos.z * 2.0 + frameTimeCounter * 0.9);
    float sparkle = smoothstep(0.82, 1.0, wave);

    vec3 viewDir = normalize(viewPos);
    float fresnel = pow(1.0 - abs(viewDir.y), 2.0);
    fresnel = clamp(fresnel, 0.30, 0.95);

    vec3 waterColor = mix(color.rgb * 0.60, skyColor, fresnel);
    waterColor += sparkle * vec3(0.40, 0.40, 0.30) * light.y;

    float isNight = 1.0 - clamp(skyColor.g * 2.0, 0.0, 1.0);
    waterColor += vec3(0.05, 0.07, 0.15) * isNight * fresnel;

    vec3 finalColor = waterColor * (light.rgb * 0.9 + 0.30);

    vec3 fogCol = mix(fogColor, vec3(0.03, 0.04, 0.12), isNight * 0.8);
    finalColor = mix(finalColor, fogCol, fogFactor * fogFactor * 0.45);

    gl_FragColor = vec4(finalColor, 0.80);
}
