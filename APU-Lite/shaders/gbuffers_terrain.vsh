#version 120
attribute vec4 mc_Entity; uniform float frameTimeCounter; uniform vec3 cameraPosition;
varying vec2 texcoord; varying vec2 lmcoord; varying vec3 normal; varying vec4 glcolor; varying vec3 worldPos; varying float fogFactor; varying float isLeaf; varying float isGrass; varying float isTrunk;
void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy; lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy; normal = normalize(gl_NormalMatrix * gl_Normal); glcolor = gl_Color;
    float blockId = mc_Entity.x; isLeaf = 0.0; isGrass = 0.0; isTrunk = 0.0;
    if (blockId == 18.0 || blockId == 161.0) isLeaf = 1.0;
    if (blockId == 31.0 || blockId == 37.0 || blockId == 38.0 || blockId == 175.0) isGrass = 1.0;
    if (blockId == 17.0 || blockId == 162.0) isTrunk = 1.0;
    vec4 pos = gl_Vertex; vec3 world = (gl_ModelViewMatrix * pos).xyz + cameraPosition;
    float windStrength = 0.03; float windSpeed = frameTimeCounter * 1.4;
    float sway = sin(world.x * 0.8 + windSpeed) * cos(world.z * 0.6 + windSpeed * 0.7);
    if (isGrass > 0.5) { pos.x += sway * windStrength * 2.0 * (1.0 - texcoord.y); pos.z += sway * windStrength * 1.2 * (1.0 - texcoord.y); }
    if (isLeaf > 0.5) { pos.x += sway * windStrength * 0.8; pos.z += cos(world.x * 0.5 + windSpeed) * windStrength * 0.6; }
    vec4 viewPos = gl_ModelViewMatrix * pos; worldPos = viewPos.xyz; fogFactor = clamp(length(viewPos.xyz) / 80.0, 0.0, 1.0); gl_Position = gl_ModelViewProjectionMatrix * pos;
}
