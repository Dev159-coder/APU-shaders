#version 120
uniform mat4 gbufferModelViewInverse;
uniform vec3 cameraPosition;
varying vec2 texcoord;
varying vec2 lmcoord;
varying vec3 normal;
varying vec4 glcolor;
varying vec3 worldPos;
varying vec3 viewPos;
varying float fogFactor;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    normal = normalize(gl_NormalMatrix * gl_Normal);
    glcolor = gl_Color;
    vec4 viewP = gl_ModelViewMatrix * gl_Vertex;
    viewPos = viewP.xyz;
    worldPos = (gbufferModelViewInverse * viewP).xyz + cameraPosition;
    fogFactor = clamp(length(viewP.xyz) / 80.0, 0.0, 1.0);
    vec4 pos = gl_Vertex;
    pos.y += sin(gl_Vertex.x * 1.5 + worldPos.z * 0.5) * 0.03;
    gl_Position = gl_ModelViewProjectionMatrix * pos;
}
