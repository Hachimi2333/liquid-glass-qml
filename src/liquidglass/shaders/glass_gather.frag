// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-gather.ts (MIT)

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D uPage;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 uRes;
    float uDpr;
    vec2 uO;
    float uSpan;
    float uReach;
    float uScale;
    float uGather;
    float uHaze;
    float uFront;
    float uWidth;
    float uRing;
    vec2 uLean;
    vec4 uWave;
    float uSplit;
    vec4 uKeep;
    float uKeepR;
    float uKeepSoft;
} ubuf;

vec4 page(vec2 p, float lod) {
    return textureLod(uPage, clamp(p / max(ubuf.uRes, vec2(1.0)), vec2(0.0), vec2(1.0)), max(lod, 0.0));
}

vec4 soft(vec2 p, float r) {
    if (r < 0.4) return page(p, 0.0);
    float lod = max(0.0, log2(max(r * ubuf.uDpr / 5.0, 1e-4)));
    vec4 acc = page(p, lod);
    for (int i = 1; i < 16; i++) {
        float fi = float(i);
        float a = fi * 2.39996;
        acc += page(p + vec2(cos(a), sin(a)) * sqrt(fi / 16.0) * r, lod);
    }
    return acc / 16.0;
}

void main() {
    vec2 px = qt_TexCoord0 * ubuf.uRes;
    vec2 d = px - ubuf.uO;
    float dist = length(d);
    vec2 dir = dist > 0.001 ? d / dist : vec2(0.0);
    float within = 1.0 - smoothstep(0.6 * ubuf.uReach, ubuf.uReach, dist);

    float near = exp(-dist / max(ubuf.uLean.y * ubuf.uSpan, 1e-3));
    vec2 move = d * ubuf.uGather * ubuf.uLean.x * near;
    float blur = ubuf.uHaze * ubuf.uWave.x * ubuf.uScale * near * near * smoothstep(48.0, 48.0 + 0.22 * ubuf.uSpan, dist);

    float u = (dist - ubuf.uFront) / max(ubuf.uWidth, 1e-3);
    float crest = exp(-u * u);
    float trough = exp(-pow(abs((u + 2.6) / 1.4), 2.0));
    move -= dir * (crest * ubuf.uWave.y - trough * ubuf.uWave.z) * ubuf.uRing * ubuf.uScale;
    blur += ubuf.uWave.w * ubuf.uScale * ubuf.uRing * exp(-pow(abs((u * 0.5 + 0.2) / 0.9), 2.0));

    move *= within;
    blur *= within;

    float shown = smoothstep(0.2, 1.2, length(move) + blur);
    if (ubuf.uKeep.z > 0.0) {
        vec2 q = abs(px - ubuf.uKeep.xy) - ubuf.uKeep.zw + ubuf.uKeepR;
        shown *= smoothstep(-0.5 - ubuf.uKeepSoft, 0.5, length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - ubuf.uKeepR);
    }
    if (shown <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    vec2 sp = px + move;
    vec4 col = soft(sp, blur);

    float split = crest * ubuf.uRing * ubuf.uSplit * ubuf.uScale * within;
    if (split > 0.3) {
        float lod = max(0.0, log2(max(blur * ubuf.uDpr / 5.0, 1e-4)));
        col.r = page(sp + dir * split, lod).r;
        col.b = page(sp - dir * split, lod).b;
    }

    fragColor = vec4(col.rgb * shown, shown) * ubuf.qt_Opacity;
}
