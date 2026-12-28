#version 120
uniform float frameTimeCounter;
uniform vec3 cameraPosition;
uniform mat4 gbufferModelViewInverse;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 normal;
varying vec4 glcolor;
varying vec3 worldPos;
varying float fogFactor;
varying float isLeaf;
varying float isGrass;
varying float isTrunk;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    normal = normalize(gl_NormalMatrix * gl_Normal);
    glcolor = gl_Color;
    isLeaf = 0.0;
    isGrass = 0.0;
    isTrunk = 0.0;

    if (gl_Color.g > gl_Color.r * 1.15 && gl_Color.g > 0.35) {
        if (gl_Normal.y > 0.5) {
            isGrass = 1.0;
        } else {
            isLeaf = 1.0;
        }
    }

    if (gl_Color.r > 0.25 && gl_Color.r > gl_Color.g * 1.1 && gl_Color.b < 0.25) {
        isTrunk = 1.0;
    }

    vec4 pos = gl_Vertex;
    vec4 viewPosition = gl_ModelViewMatrix * pos;
    vec3 world = (gbufferModelViewInverse * viewPosition).xyz + cameraPosition;

    float windStrength = 0.06;
    float windSpeed = frameTimeCounter * 1.4;
    float sway = sin(world.x * 0.8 + windSpeed) * cos(world.z * 0.6 + windSpeed * 0.7);

    if (isGrass > 0.5) {
        pos.x += sway * windStrength * 2.0 * (1.0 - texcoord.y);
        pos.z += sway * windStrength * 1.2 * (1.0 - texcoord.y);
    }

    if (isLeaf > 0.5) {
        pos.x += sway * windStrength * 0.8;
        pos.z += cos(world.x * 0.5 + windSpeed) * windStrength * 0.6;
        pos.y += sin(world.z * 0.7 + windSpeed * 0.8) * windStrength * 0.4;
    }

    vec4 viewPos = gl_ModelViewMatrix * pos;
    worldPos = viewPos.xyz;
    fogFactor = clamp(length(viewPos.xyz) / 80.0, 0.0, 1.0);
    gl_Position = gl_ModelViewProjectionMatrix * pos;
}
