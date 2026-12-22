col += vec3(0.35, 0.20, 0.60) * milky * 0.70;
col += vec3(0.9, 0.35, 0.65) * milky * noise(dir.xz * 3.0 + frameTimeCounter * 0.02) * 0.28;
col += vec3(0.2, 0.5, 0.9) * milky * noise(dir.xz * 5.0 - frameTimeCounter * 0.01) * 0.28;
float auroraBand = exp(-pow(abs(dir.y - 0.45) * 3.0, 2.0));
float auroraWave = noise(vec2(dir.x * 3.0 + frameTimeCounter * 0.15, dir.y * 8.0));
float aurora = auroraBand * smoothstep(0.35, 0.85, auroraWave);
col += vec3(0.1, 1.0, 0.5) * aurora * 0.55;
col += vec3(0.6, 0.2, 1.0) * aurora * 0.30;
