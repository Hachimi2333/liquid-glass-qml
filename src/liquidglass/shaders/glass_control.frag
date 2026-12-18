// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass controls/glass/runtime.ts FRAGMENT shader (MIT)
// Exact optical expressions preserved, adapted to Qt 6 RHI (#version 440, top-down qt_TexCoord0).

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D uBack;
layout(binding = 2) uniform sampler2D uFront;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 uSize;
    float uUnit;
    vec2 uCenter;
    vec2 uStretch;
    vec2 uHalf;
    float uRadius;
    float uBevel;
    float uRefract;
    vec2 uShift;
    float uMag;
    float uDisp;
    float uBlurC;
    float uBlurE;
    float uBlurShift;
    vec3 uSurface;
    float uTopRefl;
    vec3 uFrostCenter;
    vec3 uFrostEdge;
    float uFrost;
    float uInner;
    vec2 uLightDir;
    float uLightMix;
    float uDevicePx;
    float uRim;
    float uCaustic;
    vec4 uLight;
    float uLensOn;
    float uFgHide;
    float uShSoft;
    float uShOff;
    float uShOp;
    float uHasFront;
} ubuf;

void main() {
    vec2 px = qt_TexCoord0 * ubuf.uSize;
    vec2 p = px / vec2(ubuf.uUnit);
    vec2 st = qt_TexCoord0;
    vec4 base = texture(uBack, st);

    vec2 local = (p - ubuf.uCenter) / ubuf.uStretch;
    vec2 q = (abs(local) - ubuf.uHalf) + vec2(ubuf.uRadius);
    float dist = (length(max(q, 0.0)) + min(max(q.x, q.y), 0.0)) - ubuf.uRadius;

    vec2 qH = (abs(local) - ubuf.uHalf) + vec2(ubuf.uRadius);
    float h = sqrt(max(0.0, 1.0 - pow(1.0 - pow(clamp((-( (length(max(qH, 0.0)) + min(max(qH.x, qH.y), 0.0)) - ubuf.uRadius )) / ubuf.uBevel, 0.0, 1.0), 0.7142857142857143), 2.0)));
    vec2 qHx = (abs(local + vec2(1.25, 0.0)) - ubuf.uHalf) + vec2(ubuf.uRadius);
    vec2 qHy = (abs(local + vec2(0.0, 1.25)) - ubuf.uHalf) + vec2(ubuf.uRadius);
    float hxVal = sqrt(max(0.0, 1.0 - pow(1.0 - pow(clamp((-( (length(max(qHx, 0.0)) + min(max(qHx.x, qHx.y), 0.0)) - ubuf.uRadius )) / ubuf.uBevel, 0.0, 1.0), 0.7142857142857143), 2.0)));
    float hyVal = sqrt(max(0.0, 1.0 - pow(1.0 - pow(clamp((-( (length(max(qHy, 0.0)) + min(max(qHy.x, qHy.y), 0.0)) - ubuf.uRadius )) / ubuf.uBevel, 0.0, 1.0), 0.7142857142857143), 2.0)));
    vec3 normal = normalize(vec3(-((vec2(hxVal - h, hyVal - h) / vec2(1.25)) * vec2(42.0)), 1.0));
    float depth = clamp(1.0 - h, 0.0, 1.0);
    float edge = 1.0 - smoothstep(0.0, ubuf.uBevel * 0.35, -dist);

    vec2 qDx = (abs(local + vec2(1.25, 0.0)) - ubuf.uHalf) + vec2(ubuf.uRadius);
    vec2 qDy = (abs(local + vec2(0.0, 1.25)) - ubuf.uHalf) + vec2(ubuf.uRadius);
    vec2 sdfSlope = vec2(
        ((length(max(qDx, 0.0)) + min(max(qDx.x, qDx.y), 0.0)) - ubuf.uRadius) - dist,
        ((length(max(qDy, 0.0)) + min(max(qDy.x, qDy.y), 0.0)) - ubuf.uRadius) - dist
    );
    vec2 sdfDir = dot(sdfSlope, sdfSlope) > 0.0 ? normalize(sdfSlope) : vec2(0.0);

    vec2 refr = -((sdfDir * vec2(ubuf.uRefract)) * vec2(pow(max(edge, 0.0), 1.6)));
    vec2 origin = ubuf.uCenter + ubuf.uShift;
    vec2 magnified = local * vec2(1.0 / (ubuf.uMag * h + 1.0));
    vec2 atG = (origin + magnified + refr) * vec2(ubuf.uUnit);
    vec2 uvG = clamp(vec2(atG.x / ubuf.uSize.x, atG.y / ubuf.uSize.y), vec2(0.0005), vec2(0.9995));
    float disp = ubuf.uDisp * 0.35;
    vec2 atR = (origin + magnified + refr * vec2(disp + 1.0)) * vec2(ubuf.uUnit);
    vec2 uvR = clamp(vec2(atR.x / ubuf.uSize.x, atR.y / ubuf.uSize.y), vec2(0.0005), vec2(0.9995));
    float lod = max(mix(ubuf.uBlurC, ubuf.uBlurE, pow(max(edge, 0.0), 1.3)) + ubuf.uBlurShift, 0.0);
    vec4 texelR = textureLod(uBack, uvR, lod);
    vec4 texelG = textureLod(uBack, uvG, lod);
    vec2 atB = (origin + magnified + refr * vec2(1.0 - disp)) * vec2(ubuf.uUnit);
    vec2 uvB = clamp(vec2(atB.x / ubuf.uSize.x, atB.y / ubuf.uSize.y), vec2(0.0005), vec2(0.9995));
    vec4 texelB = textureLod(uBack, uvB, lod);

    vec3 glass = vec3(
        texelR.x + (1.0 - texelR.w) * ubuf.uSurface.x,
        texelG.y + (1.0 - texelG.w) * ubuf.uSurface.y,
        texelB.z + (1.0 - texelB.w) * ubuf.uSurface.z
    );

    float nx = local.x / ubuf.uHalf.x;
    glass = glass * pow(clamp(vec3(1.0) - vec3(1.0, 1.0, 0.72) * ((((1.0 - smoothstep(-0.05, 0.75, local.y / ubuf.uHalf.y)) * (nx * -0.12 + 1.0)) * ubuf.uTopRefl) * 0.6 + 0.02), vec3(0.0), vec3(1.0)), vec3(0.45454545454545453));

    glass = mix(glass, mix(ubuf.uFrostCenter, ubuf.uFrostEdge, pow(max(depth, 0.0), 1.6)), ubuf.uFrost);

    float up = clamp(-sdfDir.y, 0.0, 1.0);
    float left = clamp(-sdfDir.x, 0.0, 1.0);
    float right = clamp(sdfDir.x, 0.0, 1.0);
    float down = clamp(sdfDir.y, 0.0, 1.0);
    glass *= vec3(pow(clamp(1.0 - (smoothstep(ubuf.uBevel * -0.19, ubuf.uBevel * -0.024, dist) * (up + left * 0.6 + right * 0.3 + down * 0.15) * ubuf.uInner * 2.2), 0.0, 1.0), 0.45454545454545453));
    glass *= vec3(pow(clamp(1.0 - (smoothstep(ubuf.uBevel * -0.73, ubuf.uBevel * -0.13, dist) * left * ubuf.uInner * 2.0), 0.0, 1.0), 0.45454545454545453));
    glass *= vec3(pow(clamp(1.0 - (exp(-pow(abs((dist + ubuf.uBevel * 0.45) / (ubuf.uBevel * 0.26)), 2.0)) * (right * 0.9 + up * 0.5 + left * 0.4 + down * 0.3) * ubuf.uInner * 1.5), 0.0, 1.0), 0.45454545454545453));

    float lightCos = dot(sdfDir, ubuf.uLightDir);
    float facing = clamp(lightCos, 0.0, 1.0);
    vec3 rimCol = mix(vec3(1.0), mix(vec3(0.82, 0.9, 1.08), vec3(1.2, 0.95, 0.78), (1.0 - smoothstep(-0.5, 0.1, nx))), down * 0.6);
    float away = clamp(-lightCos, 0.0, 1.0);
    float lean = ubuf.uLightMix * 0.4;
    rimCol = mix(rimCol, vec3(0.12, 0.6, 1.2), mix(left, away, lean) * 0.85);
    float rimW = max(ubuf.uDevicePx * 1.1, 1.0);
    glass += rimCol * (((1.0 - smoothstep(0.0, rimW * 1.6, abs(dist + rimW * 1.8))) * mix(pow(right, 2.0) * exp(-pow(abs(local.y / 30.0), 2.0)) * 0.9 + pow(down, 2.0) * 0.2 + pow(left, 2.0) * 0.55, pow(facing, 2.0) * 0.9 + pow(away, 2.0) * 0.55, lean) * ubuf.uRim) + (pow(clamp(1.0 - normal.z, 0.0, 1.0), 6.0) * mix(right, facing, lean) * 0.02));

    glass += vec3(1.0, 0.92, 0.86) * (smoothstep(0.72, 0.98, depth) * down * ubuf.uCaustic);
    glass = mix(glass, vec3(1.0), ubuf.uLight.w * max(1.0 - length((p - ubuf.uCenter) - ubuf.uLight.xy) / max(ubuf.uLight.z, 0.001), 0.0));

    float aa = max(fwidth(dist), 0.0001);
    float mask = (1.0 - smoothstep(-aa, aa, dist)) * ubuf.uLensOn;

    vec4 fg = vec4(0.0);
    if (ubuf.uHasFront > 0.5) {
        fg = texture(uFront, st) * (1.0 - mask * (1.0 - ubuf.uFrost) * ubuf.uFgHide);
    }

    vec2 qNear = (abs(local - vec2(0.0, ubuf.uShOff)) - ubuf.uHalf) + vec2(ubuf.uRadius);
    vec2 qFar = (abs(local - vec2(0.0, ubuf.uShOff * 1.6)) - ubuf.uHalf) + vec2(ubuf.uRadius);
    float shNear = (1.0 - smoothstep(-6.0, ubuf.uShSoft, (length(max(qNear, 0.0)) + min(max(qNear.x, qNear.y), 0.0)) - ubuf.uRadius)) * ubuf.uShOp;
    float shFar = (1.0 - smoothstep(-10.0, ubuf.uShSoft * 1.5, (length(max(qFar, 0.0)) + min(max(qFar.x, qFar.y), 0.0)) - ubuf.uRadius)) * ubuf.uShOp;
    float shFade = smoothstep(-0.1, 0.9, local.y / ubuf.uHalf.y) * 0.92 + 0.08;
    float shBorder = smoothstep(0.0, 14.0, min(min(px.x, px.y), min(ubuf.uSize.x - px.x, ubuf.uSize.y - px.y)));
    float keep = pow(clamp(1.0 - clamp((shNear + shFar) * shFade * smoothstep(-4.0, 14.0, dist), 0.0, 0.85) * shBorder * ubuf.uLensOn, 0.0, 1.0), 0.45454545454545453);

    vec4 col = fg + mix(vec4(base.xyz * keep, base.w + (1.0 - base.w) * (1.0 - keep)), vec4(clamp(glass, 0.0, 1.0), 1.0), mask) * (1.0 - fg.w);
    fragColor = max(col, vec4(0.0)) * ubuf.qt_Opacity;
}
