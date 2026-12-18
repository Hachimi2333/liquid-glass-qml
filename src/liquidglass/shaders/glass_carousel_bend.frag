// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-carousel.tsx BEND_FRAGMENT / HorizonX Glass Edge Slider law (MIT)
// Adapted for Qt Quick ShaderEffectSource (mipmapped slide strip) across D3D11/Vulkan/Metal/OpenGL.

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D uSource;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 uWindow;
    float uDepth;
    float uMeet;
    float uPush;
    float uReach;
    float uSwell;
    float uSwellReach;
    float uBow;
    float uSplit;
    float uTurn;
    float uBlur;
    float uFadeOnly;
} ubuf;

float fall(float d, float l) {
    float e = exp(-ubuf.uDepth / max(l, 1e-3));
    return max(0.0, (exp(-d / max(l, 1e-3)) - e) / max(1.0 - e, 1e-4));
}

vec2 turn(vec2 a) {
    return ubuf.uTurn > 0.5 ? a.yx : a;
}

vec4 sampleStrip(vec2 pxCoord, float lod) {
    vec2 win = turn(ubuf.uWindow);
    vec2 uv = turn(pxCoord) / max(win, vec2(1.0));
    if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
        return vec4(0.0);
    }
    return textureLod(uSource, clamp(uv, vec2(0.0005), vec2(0.9995)), max(lod, 0.0));
}

void main() {
    vec2 winPx = turn(ubuf.uWindow);
    vec2 at = turn(qt_TexCoord0 * winPx);
    float left = at.x;
    float right = ubuf.uWindow.x - at.x;
    float edgeDist = min(left, right);

    float fadeM = clamp(edgeDist / max(ubuf.uMeet, 1.0), 0.0, 1.0);
    if (ubuf.uFadeOnly > 0.5) {
        float lod = ubuf.uBlur > 0.0 ? (1.0 - fadeM) * log2(max(ubuf.uBlur, 1.0)) : 0.0;
        vec4 c = sampleStrip(at, lod);
        fragColor = c * fadeM * ubuf.qt_Opacity;
        return;
    }

    float mid = ubuf.uWindow.y * 0.5;
    float yn = clamp((at.y - mid) / max(mid * 1.3, 1.0), -1.0, 1.0);
    float push = ubuf.uPush * (1.0 + ubuf.uBow * (1.0 - yn * yn)) * (fall(left, ubuf.uReach) - fall(right, ubuf.uReach));
    float swell = 1.0 + ubuf.uSwell * (fall(left, ubuf.uSwellReach) + fall(right, ubuf.uSwellReach));
    vec2 s = vec2(at.x + push, mid + (at.y - mid) / max(swell, 1e-3));

    float lod = (ubuf.uBlur > 0.0 && edgeDist < ubuf.uMeet)
        ? (1.0 - clamp(edgeDist / max(ubuf.uMeet, 1.0), 0.0, 1.0)) * log2(max(ubuf.uBlur, 1.0))
        : 0.0;

    vec4 c = sampleStrip(s, lod);
    if (ubuf.uSplit > 0.0 && c.a > 0.0) {
        vec2 far = vec2(push * ubuf.uSplit, 0.0);
        vec4 r = sampleStrip(s + far, lod);
        vec4 b = sampleStrip(s - far, lod);
        c = vec4(
            r.a > 0.0 ? r.r / r.a * c.a : c.r,
            c.g,
            b.a > 0.0 ? b.b / b.a * c.a : c.b,
            c.a
        );
    }

    // Soft edge fade when fade is enabled alongside bend
    if (ubuf.uBlur > 0.0) {
        c *= smoothstep(0.0, max(ubuf.uDepth * 0.35, 1.0), edgeDist);
    }
    fragColor = c * ubuf.qt_Opacity;
}
