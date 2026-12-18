// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-wave-renderer.ts BLUR_FRAG (MIT)

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D uTex;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 uStep;
    float uSigma;
} ubuf;

void main() {
    float r = ceil(max(ubuf.uSigma, 0.1) * 3.0);
    vec4 acc = vec4(0.0);
    float wsum = 0.0;
    for (float i = -36.0; i <= 36.0; i += 1.0) {
        if (abs(i) > r) continue;
        float w = exp(-0.5 * i * i / max(ubuf.uSigma * ubuf.uSigma, 1e-4));
        acc += texture(uTex, clamp(qt_TexCoord0 + ubuf.uStep * i, vec2(0.001), vec2(0.999))) * w;
        wsum += w;
    }
    fragColor = (acc / max(wsum, 1e-5)) * ubuf.qt_Opacity;
}
