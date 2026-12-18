// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass engine.ts FRAGMENT shader (MIT — https://github.com/bilalgursen/liquid-glass)
// Adapted for Qt 6 RHI (#version 440, std140 UBO, top-down qt_TexCoord0, shared backdrop UV mapping).

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D uBack;
layout(binding = 2) uniform sampler2D uFront;
layout(binding = 3) uniform sampler2D uFrostPic;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 uSize;
    vec2 uCenter;
    vec2 uHalf;
    vec2 uLightDir;
    vec2 uRoom;

    float uUnit;
    float uDevicePx;
    float uRadius;
    float uBevel;
    float uBodyX;
    float uBand;
    float uCssPx;
    float uHasBackdrop;

    vec4 uBackRect;
    vec2 uBackCross;
    vec4 uFrontRect;

    vec4 uCorners;
    vec4 uFieldCorners;
    vec3 uDrop;
    float uDropCount;
    vec4 uDrops0;
    vec4 uDrops1;
    vec4 uDrops2;
    vec4 uDrops3;

    vec4 uBlob;
    vec2 uBlobShape;
    vec2 uBlobNeck;
    vec2 uBlobFade;
    vec4 uBlobMat;
    vec4 uBlobLine;
    vec4 uBlobLook;

    float uRim;
    float uCaustic;
    float uInner;
    float uTopRefl;
    float uTopBase;
    float uRimWidth;
    float uFresnel;
    float uShadow;
    float uShadowSoft;
    float uShadowOffset;
    float uShadowFlush;
    float uLightMix;
    float uEdgeClear;

    vec3 uSurface;
    vec3 uColor;
    vec3 uBorder;
    float uBorderWidth;
    float uBorderAlpha;
    vec4 uOutline;
    float uOutlineWidth;

    float uTextured;
    float uRefract;
    float uMag;
    float uDisp;
    float uBlurCenter;
    float uBlurEdge;
    float uBlurShift;
    float uFrost;
    float uFrostBlur;
    float uFrostMix;
    float uFrostEdge;
    float uSaturation;
    float uBendCurve;
    float uEdgeBand;
    float uHasFront;

    vec2 uRadial;
    vec4 uBezel;
    float uBezelShine;
    vec4 uGlow;
    vec2 uGlowHalo;
    float uGlowBlob;
    vec4 uLight;

    vec4 uFrostPass;
    vec4 uMirror;
    vec4 uSeen;
    vec2 uBounce;
    float uFall;
    float uSoft;
    vec2 uUnder;
    float uReach;

    float uNearCount;
    float uNearFade;
    vec4 uNear0;
    vec4 uNear1;
    vec4 uNear2;
    vec4 uNear3;
    vec4 uNearShape0;
    vec4 uNearShape1;
    vec4 uNearShape2;
    vec4 uNearShape3;
    vec4 uNearTint0;
    vec4 uNearTint1;
    vec4 uNearTint2;
    vec4 uNearTint3;
    vec4 uNearLine0;
    vec4 uNearLine1;
    vec4 uNearLine2;
    vec4 uNearLine3;
    vec4 uNearLook0;
    vec4 uNearLook1;
    vec4 uNearLook2;
    vec4 uNearLook3;
    vec4 uNearShade0;
    vec4 uNearShade1;
    vec4 uNearShade2;
    vec4 uNearShade3;
    vec4 uNearMirror0;
    vec4 uNearMirror1;
    vec4 uNearMirror2;
    vec4 uNearMirror3;
    vec4 uNearGlow0;
    vec4 uNearGlow1;
    vec4 uNearGlow2;
    vec4 uNearGlow3;
    vec4 uNearLight0;
    vec4 uNearLight1;
    vec4 uNearLight2;
    vec4 uNearLight3;
    vec2 uNearPair0;
    vec2 uNearPair1;
    vec2 uNearPair2;
    vec2 uNearPair3;
} ubuf;

vec4 getDrop(int i) {
    if (i == 0) return ubuf.uDrops0;
    if (i == 1) return ubuf.uDrops1;
    if (i == 2) return ubuf.uDrops2;
    return ubuf.uDrops3;
}
vec4 getNear(int i) {
    if (i == 0) return ubuf.uNear0;
    if (i == 1) return ubuf.uNear1;
    if (i == 2) return ubuf.uNear2;
    return ubuf.uNear3;
}
vec4 getNearShape(int i) {
    if (i == 0) return ubuf.uNearShape0;
    if (i == 1) return ubuf.uNearShape1;
    if (i == 2) return ubuf.uNearShape2;
    return ubuf.uNearShape3;
}
vec4 getNearTint(int i) {
    if (i == 0) return ubuf.uNearTint0;
    if (i == 1) return ubuf.uNearTint1;
    if (i == 2) return ubuf.uNearTint2;
    return ubuf.uNearTint3;
}
vec4 getNearLine(int i) {
    if (i == 0) return ubuf.uNearLine0;
    if (i == 1) return ubuf.uNearLine1;
    if (i == 2) return ubuf.uNearLine2;
    return ubuf.uNearLine3;
}
vec4 getNearLook(int i) {
    if (i == 0) return ubuf.uNearLook0;
    if (i == 1) return ubuf.uNearLook1;
    if (i == 2) return ubuf.uNearLook2;
    return ubuf.uNearLook3;
}
vec4 getNearShade(int i) {
    if (i == 0) return ubuf.uNearShade0;
    if (i == 1) return ubuf.uNearShade1;
    if (i == 2) return ubuf.uNearShade2;
    return ubuf.uNearShade3;
}
vec4 getNearMirror(int i) {
    if (i == 0) return ubuf.uNearMirror0;
    if (i == 1) return ubuf.uNearMirror1;
    if (i == 2) return ubuf.uNearMirror2;
    return ubuf.uNearMirror3;
}
vec4 getNearGlow(int i) {
    if (i == 0) return ubuf.uNearGlow0;
    if (i == 1) return ubuf.uNearGlow1;
    if (i == 2) return ubuf.uNearGlow2;
    return ubuf.uNearGlow3;
}
vec4 getNearLight(int i) {
    if (i == 0) return ubuf.uNearLight0;
    if (i == 1) return ubuf.uNearLight1;
    if (i == 2) return ubuf.uNearLight2;
    return ubuf.uNearLight3;
}
vec2 getNearPair(int i) {
    if (i == 0) return ubuf.uNearPair0;
    if (i == 1) return ubuf.uNearPair1;
    if (i == 2) return ubuf.uNearPair2;
    return ubuf.uNearPair3;
}

vec2 toUv(vec2 d) {
    vec2 q = (d * ubuf.uUnit) / max(ubuf.uSize, vec2(1.0));
    vec2 st = ubuf.uBackRect.xy + q * ubuf.uBackRect.zw + q.yx * ubuf.uBackCross;
    return clamp(st, vec2(0.0005), vec2(0.9995));
}

vec3 backdrop(vec2 st, float lod) {
    if (ubuf.uHasBackdrop < 0.5) {
        return ubuf.uSurface;
    }
    vec4 c = textureLod(uBack, st, max(lod, 0.0));
    return c.rgb + (1.0 - c.a) * ubuf.uSurface;
}

vec3 around(vec2 d, float spread) {
    if (ubuf.uHasBackdrop < 0.5 || ubuf.uReach <= 0.0) {
        return ubuf.uSurface;
    }
    vec2 st = toUv(d);
    float dprFactor = 1.0 / max(ubuf.uDevicePx * ubuf.uUnit, 1e-3);
    float lod = log2(max(spread * ubuf.uUnit * dprFactor, 1.0));
    vec4 c = textureLod(uBack, st, lod);
    return c.rgb + (1.0 - c.a) * ubuf.uSurface;
}

// Separate the channels before filtering. A fully frosted lens must still
// respond to dispersion. Skip extra texture reads for subpixel differences.
vec3 dispersed(vec2 p, vec2 spread, float lod) {
    if (dot(spread, spread) * ubuf.uUnit * ubuf.uUnit < 0.01)
        return backdrop(toUv(p), lod);
    return vec3(backdrop(toUv(p + spread), lod).r,
                backdrop(toUv(p), lod).g,
                backdrop(toUv(p - spread), lod).b);
}

vec3 frosted(vec2 p, float sigma, vec2 spread) {
    float lod = max(log2(max(sigma * 0.8 * ubuf.uUnit, 1e-4)) - 0.5, 0.0);
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < 32; i++) {
        float f = float(i) + 0.5;
        float r = sqrt(f / 32.0) * 2.5 * sigma;
        float a = f * 2.39996323;
        float w = exp(-0.5 * r * r / max(sigma * sigma, 1e-6));
        sum += dispersed(p + r * vec2(cos(a), sin(a)), spread, lod) * w;
        total += w;
    }
    return sum / max(total, 1e-5);
}

vec4 foreground(vec2 q) {
    vec2 st = ubuf.uFrontRect.xy + q * ubuf.uFrontRect.zw;
    return textureLod(uFront, clamp(st, 0.0, 1.0), 0.0);
}

vec3 bent(vec2 p, vec2 bend, float split, float lod) {
    vec3 color = dispersed(p + bend, bend * split, lod);
    if (ubuf.uHasFront > 1.5) {
        vec4 labels = foreground((p + bend) * ubuf.uUnit / ubuf.uSize);
        color = labels.rgb + color * (1.0 - labels.a);
    }
    return color;
}

float roundRect(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float bodyRect(vec2 p, vec4 r) {
    float corner = p.x < 0.0 ? (p.y < 0.0 ? r.x : r.w) : (p.y < 0.0 ? r.y : r.z);
    return roundRect(p, ubuf.uHalf, corner);
}

float melt(float a, float b, float k) {
    float h = clamp(0.5 + 0.5 * (a - b) / k, 0.0, 1.0);
    return mix(a, b, h) - k * h * (1.0 - h);
}

float bodyShape(vec2 p) {
    float body = bodyRect(p - vec2(ubuf.uBodyX, 0.0), ubuf.uCorners);
    if (ubuf.uDrop.y > 0.0) {
        float d = length(p - vec2(ubuf.uDrop.x, 0.0)) - ubuf.uDrop.y;
        float k = max(ubuf.uDrop.z, 1e-3);
        float h = clamp(0.5 + 0.5 * (d - body) / k, 0.0, 1.0);
        body = mix(d, body, h) - k * h * (1.0 - h);
    }
    for (int i = 0; i < 4; i++) {
        if (float(i) >= ubuf.uDropCount) break;
        vec4 dr = getDrop(i);
        body = melt(length(p - dr.xy) - dr.z, body, max(dr.w, 1e-3));
    }
    return body;
}

float blobSoft(vec2 p) {
    float k = ubuf.uBlobShape.y;
    if (ubuf.uBlobNeck.y > 0.0) {
        float n = (p.x - ubuf.uBlobNeck.x) / ubuf.uBlobNeck.y;
        k *= exp(0.2 - sqrt(n * n + 0.04));
    }
    if (ubuf.uBlobFade.x > 0.0) {
        float back = smoothstep(-ubuf.uHalf.y, -ubuf.uHalf.y + 2.0 * ubuf.uHalf.y * max(ubuf.uBlobFade.y, 0.01), p.y * sign(ubuf.uBlob.y));
        k *= mix(1.0, back, ubuf.uBlobFade.x);
    }
    return max(k, 1e-3);
}

float selfShape(vec2 p) {
    float s = bodyShape(p);
    if (ubuf.uBlobShape.y <= 0.0) return s;
    return melt(roundRect(p - ubuf.uBlob.xy, ubuf.uBlob.zw, ubuf.uBlobShape.x), s, blobSoft(p));
}

float nearBox(int i, vec2 p) {
    vec4 n = getNear(i);
    vec4 ns = getNearShape(i);
    return roundRect(p - n.xy, n.zw, ns.x);
}

float shape(vec2 p) {
    float s = selfShape(p);
    for (int i = 0; i < 4; i++) {
        if (float(i) >= ubuf.uNearCount) break;
        s = melt(nearBox(i, p), s, max(getNearShape(i).z, 1e-3));
    }
    return s;
}

float caster(vec2 p) {
    return ubuf.uBlobShape.y > 0.0 && ubuf.uBlobLine.z > 0.5 ? bodyShape(p) : shape(p);
}

float field(vec2 p) {
    float f = bodyRect(p - vec2(ubuf.uBodyX, 0.0), ubuf.uFieldCorners);
    if (ubuf.uBlobShape.y > 0.0) {
        f = melt(roundRect(p - ubuf.uBlob.xy, ubuf.uBlob.zw, ubuf.uBlobShape.x), f, blobSoft(p));
    }
    for (int i = 0; i < 4; i++) {
        if (float(i) >= ubuf.uNearCount) break;
        vec4 n = getNear(i);
        vec4 ns = getNearShape(i);
        f = melt(roundRect(p - n.xy, n.zw, ns.y), f, max(ns.z, 1e-3));
    }
    return f;
}

float dim(float k) { return pow(clamp(k, 0.0, 1.0), 1.0 / 2.2); }
vec3 dim3(vec3 k) { return pow(clamp(k, 0.0, 1.0), vec3(1.0 / 2.2)); }

float height(vec2 p, float bevel) {
    float t = pow(clamp(-shape(p) / bevel, 0.0, 1.0), 1.0 / 1.4);
    return sqrt(max(0.0, 1.0 - (1.0 - t) * (1.0 - t)));
}

float radialRatio(float d) {
    return clamp(1.0 - abs(d) / max(min(ubuf.uHalf.x, ubuf.uHalf.y) * ubuf.uEdgeBand / 0.35, 1e-4), 0.0, 1.0);
}

vec2 radialBend(vec2 q, float d) {
    vec2 c = q - vec2(ubuf.uBodyX, 0.0);
    float k = pow(radialRatio(d), ubuf.uBendCurve) * (1.0 - smoothstep(-0.5 * ubuf.uCssPx, 1.5 * ubuf.uCssPx, d));
    return -c / max(length(c), 1e-4) * k * ubuf.uRadial;
}

vec3 frostedRadial(vec2 q, float dq, float sigma) {
    float lod = max(log2(max(sigma * 0.8 * ubuf.uUnit, 1e-4)) - 0.5, 0.0);
    vec3 sum = vec3(0.0);
    float total = 0.0;
    for (int i = 0; i < 32; i++) {
        float f = float(i) + 0.5;
        float r = sqrt(f / 32.0) * 2.5 * sigma;
        float a = f * 2.39996323;
        vec2 t = q + r * vec2(cos(a), sin(a));
        float dt = shape(t);
        float w = exp(-0.5 * r * r / max(sigma * sigma, 1e-6)) * step(dt, 0.0);
        vec2 offset = radialBend(t, dt);
        sum += dispersed(ubuf.uCenter + t + offset, offset * (ubuf.uDisp * 0.35), lod) * w;
        total += w;
    }
    if (total > 1e-4) return sum / total;
    vec2 offset = radialBend(q, dq);
    return dispersed(ubuf.uCenter + q + offset, offset * (ubuf.uDisp * 0.35), lod);
}

float frostDeep(float d) {
    if (ubuf.uFrostPass.x < 1.5) return 0.0;
    float band = 4.0 * ubuf.uFrostPass.y * ubuf.uDevicePx;
    return 1.0 - smoothstep(-band, -0.5 * band, d);
}

vec3 frostPicture() {
    return texture(uFrostPic, qt_TexCoord0).rgb;
}

void main() {
    bool pre = ubuf.uFrostPass.x > 0.5 && ubuf.uFrostPass.x < 1.5;
    float frostReach = pre ? 1.0 + 2.0 * ubuf.uFrostPass.y * ubuf.uDevicePx : 1.0;
    vec2 px = qt_TexCoord0 * ubuf.uSize;
    vec2 local = px / ubuf.uUnit - ubuf.uCenter;
    float dist = shape(local);

    float side = -1.0;
    float share = 1.0;
    float mine = dist;
    float nearTotal = 1.0;
    float nearT[4] = float[4](0.0, 0.0, 0.0, 0.0);
    float nearD[4] = float[4](0.0, 0.0, 0.0, 0.0);
    float scale = 1.0;
    float bevel = ubuf.uBevel;
    float refract = ubuf.uRefract;
    float blurShift = ubuf.uBlurShift;
    float shadowAmount = ubuf.uShadow;
    float shadowSoft = ubuf.uShadowSoft;
    float shadowOffset = ubuf.uShadowOffset;
    float ny = local.y / ubuf.uHalf.y;
    float nx = (local.x - ubuf.uBodyX) / ubuf.uHalf.x;
    float ly = local.y;
    vec2 lightDir = ubuf.uLightDir;
    vec3 lineColor = ubuf.uBorder;
    float lineAlpha = step(1e-4, ubuf.uBorderWidth) * ubuf.uBorderAlpha;
    float lineWidth = ubuf.uBorderWidth;
    vec3 mirrorShape = vec3(ubuf.uMirror.z, ubuf.uReach, ubuf.uSoft);
    float glowNear = 0.0;
    float lightNear = 0.0;
    float ownLight = 1.0;

    if (ubuf.uNearCount > 0.0) {
        mine = selfShape(local);
        float nearest = 1e9;
        float sumScale = 1.0;
        float sumBevel = ubuf.uBevel;
        float sumRefract = ubuf.uRefract;
        vec3 sumShadow = vec3(ubuf.uShadow, ubuf.uShadowSoft, ubuf.uShadowOffset);
        vec3 sumPlace = vec3(ny, nx, ly);
        vec2 sumDir = ubuf.uLightDir;
        vec3 sumLine = ubuf.uBorder * lineAlpha;
        float sumAlpha = lineAlpha;
        float sumWidth = ubuf.uBorderWidth * lineAlpha;
        vec3 sumMirror = mirrorShape;
        float apartAll = 0.0;
        float glowJoined = 0.0;
        float lightJoined = 0.0;
        for (int i = 0; i < 4; i++) {
            if (float(i) >= ubuf.uNearCount) break;
            float d = nearBox(i, local);
            nearD[i] = d;
            nearest = min(nearest, d);
            vec4 ns = getNearShape(i);
            float t = clamp(0.5 + (mine - d) / max(ns.z, 1e-3), 0.0, 1.0);
            nearT[i] = t;
            float r = t / max(1.0 - t, 1e-4);
            nearTotal += r;
            vec4 n = getNear(i);
            vec4 nl = getNearLine(i);
            vec4 nlk = getNearLook(i);
            vec4 nsh = getNearShade(i);
            vec4 nm = getNearMirror(i);
            vec4 ng = getNearGlow(i);
            vec4 nlg = getNearLight(i);
            vec2 np = getNearPair(i);
            sumScale += r * nsh.w;
            sumBevel += r * ns.w;
            sumRefract += r * nlk.x;
            sumShadow += r * nsh.xyz;
            sumPlace += r * vec3((local.y - n.y) / n.w, (local.x - n.x) / n.z, local.y - n.y);
            sumDir += r * vec2(cos(nlk.w), sin(nlk.w));
            float a = nl.w;
            sumLine += r * a * nl.rgb;
            sumAlpha += r * a;
            sumWidth += r * a * nlk.z;
            sumMirror += r * nm.xyz;

            float join = np.y * exp(-max(d - mine, 0.0) / max(ubuf.uHalf.y * ubuf.uNearFade, 0.5));
            float apart = r * (1.0 - join);
            apartAll += apart;
            vec2 gd = (local - ng.xy) / max(ng.z, 1.0);
            float glow = ng.w * exp(-dot(gd, gd));
            float lgt = nlg.w * max(1.0 - length(local - nlg.xy) / max(nlg.z, 1e-3), 0.0);
            glowNear += apart * glow;
            lightNear += apart * lgt;
            glowJoined += join * glow;
            lightJoined += join * lgt;
        }
        side = mine - nearest;
        share = clamp(0.5 - side / (4.0 * ubuf.uDevicePx), 0.0, 1.0);
        scale = sumScale / nearTotal;
        bevel = sumBevel / nearTotal;
        refract = sumRefract / nearTotal;
        blurShift = ubuf.uBlurShift + log2(max(scale, 1e-3));
        shadowAmount = sumShadow.x / nearTotal;
        shadowSoft = sumShadow.y / nearTotal;
        shadowOffset = sumShadow.z / nearTotal;
        ny = sumPlace.x / nearTotal;
        nx = sumPlace.y / nearTotal;
        ly = sumPlace.z / nearTotal;
        if (dot(sumDir, sumDir) > 1e-6) lightDir = normalize(sumDir);
        lineAlpha = sumAlpha / nearTotal;
        if (sumAlpha > 1e-4) {
            lineColor = sumLine / sumAlpha;
            lineWidth = sumWidth / sumAlpha;
        }
        mirrorShape = sumMirror / nearTotal;
        glowNear = glowNear / nearTotal + glowJoined;
        lightNear = lightNear / nearTotal + lightJoined;
        ownLight = 1.0 - apartAll / nearTotal;
    }

    float vFade = smoothstep(-0.1, 0.9, ny) * 0.92 + 0.08;
    float outside = mix(smoothstep(-4.0 * scale, 14.0 * scale, dist), 1.0, ubuf.uShadowFlush);
    float nearS = 1.0 - smoothstep(-6.0 * scale, shadowSoft, caster(local - vec2(0.0, shadowOffset)));
    float farS = 1.0 - smoothstep(-10.0 * scale, shadowSoft * 1.5, caster(local - vec2(0.0, shadowOffset * 1.6)));
    float border = min(min(px.x - ubuf.uRoom.x, px.y - ubuf.uRoom.y), min(ubuf.uSize.x - px.x - ubuf.uRoom.x, ubuf.uSize.y - px.y));
    float sh = clamp((nearS + farS) * shadowAmount * vFade * outside, 0.0, 0.85) * smoothstep(0.0, 14.0, border);

    float stacked = 0.0;
    if (ubuf.uNearCount > 0.0) {
        for (int i = 0; i < 4; i++) {
            if (float(i) >= ubuf.uNearCount) break;
            vec4 n = getNear(i);
            float gapX = abs(n.x - ubuf.uBodyX) - ubuf.uHalf.x - n.z;
            float gapY = abs(n.y) - ubuf.uHalf.y - n.w;
            stacked = max(stacked, smoothstep(0.0, 1.0, (gapY - gapX) / max(min(ubuf.uHalf.y, n.w), 1e-3)));
        }
        if (stacked > 0.0) {
            bool alone = ubuf.uBlobShape.y > 0.0 && ubuf.uBlobLine.z > 0.5;
            vec2 nearAt = local - vec2(0.0, ubuf.uShadowOffset);
            vec2 farAt = local - vec2(0.0, ubuf.uShadowOffset * 1.6);
            float ownNear = 1.0 - smoothstep(-6.0, ubuf.uShadowSoft, alone ? bodyShape(nearAt) : selfShape(nearAt));
            float ownFar = 1.0 - smoothstep(-10.0, ubuf.uShadowSoft * 1.5, alone ? bodyShape(farAt) : selfShape(farAt));
            float ownFade = smoothstep(-0.1, 0.9, local.y / ubuf.uHalf.y) * 0.92 + 0.08;
            float ownOutside = mix(smoothstep(-4.0, 14.0, mine), 1.0, ubuf.uShadowFlush);
            float ownSh = clamp((ownNear + ownFar) * ubuf.uShadow * ownFade * ownOutside, 0.0, 0.85) * smoothstep(0.0, 14.0, border);
            sh = mix(sh, ownSh, stacked);
        }
    }
    vec4 outsideCol = vec4(0.0, 0.0, 0.0, 1.0 - dim(1.0 - sh));

    float glowAt = 0.0;
    if (ubuf.uGlow.w > 0.0) {
        vec2 gd = (local - ubuf.uGlow.xy) / max(ubuf.uGlow.z, 1.0);
        glowAt = ubuf.uGlow.w * exp(-dot(gd, gd));
        if (ubuf.uGlowHalo.x > 0.5) {
            float edgeDist = ubuf.uGlowHalo.x > 1.5 ? roundRect(local - ubuf.uBlob.xy, ubuf.uBlob.zw, ubuf.uBlobShape.x) : bodyRect(local - vec2(ubuf.uBodyX, 0.0), ubuf.uCorners);
            float halo = glowAt * ubuf.uGlowHalo.y * exp(-max(edgeDist, 0.0) / 28.0) * smoothstep(0.0, 14.0, border);
            float pageL = max(dot(ubuf.uSurface, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
            float pageMax = max(max(ubuf.uSurface.r, ubuf.uSurface.g), ubuf.uSurface.b);
            float hCover = clamp((pow(pageL, 1.0 / (1.0 + halo)) / pageL - 1.0) * pageMax / max(1.0 - pageMax, 1e-3), 0.0, 1.0);
            outsideCol = vec4(ubuf.uSurface / max(pageMax, 1e-3) * hCover, hCover + outsideCol.a * (1.0 - hCover));
        }
    }

    float aa = max(fwidth(dist), 1e-4);
    float mask = 1.0 - smoothstep(-aa, aa, dist);
    float cover = 1.0;
    if (ubuf.uNearCount > 0.0) {
        outsideCol *= stacked > 0.0 ? mix(share, 1.0, stacked) : share;
        float fade = 4.0 * ubuf.uCssPx;
        for (int i = 0; i < 4; i++) {
            if (float(i) >= ubuf.uNearCount) break;
            float s = mine - nearD[i];
            if (getNearPair(i).x > 0.5) cover *= step(s, fade + 2.0 * ubuf.uDevicePx);
            else cover *= 1.0 - smoothstep(-fade, fade, s);
        }
        if (cover <= 0.0 && !pre) {
            fragColor = outsideCol * (1.0 - mask) * ubuf.qt_Opacity;
            return;
        }
    }
    if (mask <= 0.0 && !pre) {
        fragColor = outsideCol * ubuf.qt_Opacity;
        return;
    }

    float lit = 1.0;
    if (ubuf.uBlobShape.y > 0.0) lit = 1.0 - smoothstep(-2.0, 8.0, bodyRect(local - vec2(ubuf.uBodyX, 0.0), ubuf.uCorners));
    float own = (1.0 - lit) * ubuf.uBlobLine.z;
    float frostCover = mix(ubuf.uFrost, ubuf.uBlobMat.x, own);
    float frostBlur = mix(ubuf.uFrostBlur, ubuf.uBlobMat.y, own);
    float bendCurve = mix(ubuf.uBendCurve, ubuf.uBlobMat.z, own);
    float edgeBand = mix(ubuf.uEdgeBand, ubuf.uBlobMat.w, own);

    float e = 1.25 * scale;
    float h = height(local, bevel);
    vec2 grad = vec2(height(local + vec2(e, 0.0), bevel) - h, height(local + vec2(0.0, e), bevel) - h) / e;
    vec3 normal = normalize(vec3(-grad * 42.0 * scale, 1.0));
    float depth = clamp(1.0 - h, 0.0, 1.0);
    float edge = 1.0 - smoothstep(0.0, bevel * edgeBand, -dist);
    vec2 dir = normalize(vec2(shape(local + vec2(e, 0.0)) - dist, shape(local + vec2(0.0, e)) - dist) + 1e-6);

    vec3 glass;
    if (ubuf.uTextured > 0.5 && ubuf.uBezel.x > 0.0) {
        float fd = field(local);
        vec2 way = normalize(vec2(field(local + vec2(e, 0.0)) - fd, field(local + vec2(0.0, e)) - fd) + 1e-6);
        float x = clamp(-dist / ubuf.uBezel.x, 0.0, 1.0);
        float pull = ubuf.uBezel.y * (1.0 - sqrt(max(0.0, (2.0 - x) * x)));
        vec2 middle = ubuf.uCenter + vec2(ubuf.uBodyX, 0.0);
        vec2 base = middle + (local - vec2(ubuf.uBodyX, 0.0)) / ubuf.uBezel.z - way * pull;
        vec2 spread = way * pull * ubuf.uBezel.w;
        bool split = dot(spread, spread) * ubuf.uUnit * ubuf.uUnit >= 0.04;
        if (frostBlur > 0.0 && dist < frostReach) {
            float deep = frostDeep(dist);
            vec3 frost = deep > 0.0 ? frostPicture() : vec3(0.0);
            if (deep < 1.0) {
                vec3 here = frosted(base, frostBlur, spread * 0.7778);
                frost = mix(here, frost, deep);
            }
            if (pre) {
                fragColor = vec4(frost, 1.0) * ubuf.qt_Opacity;
                return;
            }
            glass = frost;
        } else if (split) {
            float wide = max(log2(max(length(spread) * ubuf.uUnit / 3.0, 1.0)), 0.0);
            vec3 a = backdrop(toUv(base + spread), wide);
            vec3 b = backdrop(toUv(base + spread * 0.6667), wide);
            vec3 c = backdrop(toUv(base + spread * 0.3333), wide);
            vec3 d = backdrop(toUv(base), wide);
            vec3 f = backdrop(toUv(base - spread * 0.3333), wide);
            vec3 g = backdrop(toUv(base - spread * 0.6667), wide);
            vec3 k = backdrop(toUv(base - spread), wide);
            glass = vec3(
                (a.r + b.r * 0.6667 + c.r * 0.3333) * 0.5,
                (b.g * 0.3333 + c.g * 0.6667 + d.g + f.g * 0.6667 + g.g * 0.3333) / 3.0,
                (f.b * 0.3333 + g.b * 0.6667 + k.b) * 0.5);
        } else {
            glass = backdrop(toUv(base), 0.0);
        }
        if (ubuf.uSaturation != 1.0) glass = max(mix(vec3(dot(glass, vec3(0.2126, 0.7152, 0.0722))), glass, ubuf.uSaturation), 0.0);
    } else if (ubuf.uTextured > 0.5 && (ubuf.uRadial.x > 0.0 || ubuf.uRadial.y > 0.0)) {
        float ratio = radialRatio(dist);
        float sharpLod = max(ubuf.uBlurShift, 0.0);
        if (ubuf.uFrostBlur > 0.0 && dist < frostReach) {
            float deep = frostDeep(dist);
            vec3 frost = deep > 0.0 ? frostPicture() : vec3(0.0);
            if (deep < 1.0) frost = mix(frostedRadial(local, dist, ubuf.uFrostBlur * mix(1.0, ubuf.uFrostEdge, pow(ratio, 1.3))), frost, deep);
            if (pre) {
                fragColor = vec4(frost, 1.0) * ubuf.qt_Opacity;
                return;
            }
            glass = ubuf.uFrostMix < 1.0 ? mix(bent(ubuf.uCenter + local, radialBend(local, dist), ubuf.uDisp * 0.35, sharpLod), frost, ubuf.uFrostMix) : frost;
        } else {
            glass = bent(ubuf.uCenter + local, radialBend(local, dist), ubuf.uDisp * 0.35, sharpLod);
        }
        if (ubuf.uSaturation != 1.0) glass = max(mix(vec3(dot(glass, vec3(0.2126, 0.7152, 0.0722))), glass, ubuf.uSaturation), 0.0);
    } else if (ubuf.uTextured > 0.5) {
        float bendEdge = edge;
        vec2 bendDir = dir;
        if (ubuf.uBand > 0.0) {
            float fd = field(local);
            bendDir = normalize(vec2(field(local + vec2(e, 0.0)) - fd, field(local + vec2(0.0, e)) - fd) + 1e-6);
            bendEdge = 1.0 - smoothstep(0.0, ubuf.uBand, -fd);
        }
        vec2 magnified = local / (ubuf.uMag * h + 1.0);
        vec2 bend = -bendDir * refract * pow(max(bendEdge, 0.0), bendCurve);
        float split = ubuf.uDisp * 0.35 * (1.0 - own);
        float lod = max(mix(ubuf.uBlurCenter, ubuf.uBlurEdge, pow(max(bendEdge, 0.0), 1.3)) + blurShift, 0.0);
        vec2 at = ubuf.uCenter + magnified;
        if (frostBlur > 0.0 && dist < frostReach) {
            float deep = frostDeep(dist);
            vec3 frost = deep > 0.0 ? frostPicture() : vec3(0.0);
            if (deep < 1.0) frost = mix(frosted(at + bend, frostBlur * mix(1.0, ubuf.uFrostEdge, pow(max(bendEdge, 0.0), 1.3)), bend * split), frost, deep);
            if (pre) {
                fragColor = vec4(frost, 1.0) * ubuf.qt_Opacity;
                return;
            }
            glass = ubuf.uFrostMix < 1.0 ? mix(bent(at, bend, split, lod), frost, ubuf.uFrostMix) : frost;
        } else {
            glass = bent(at, bend, split, lod);
        }
        float vivid = mix(ubuf.uSaturation, ubuf.uBlobLook.w, own);
        if (vivid != 1.0) glass = max(mix(vec3(dot(glass, vec3(0.2126, 0.7152, 0.0722))), glass, vivid), 0.0);
    } else {
        glass = mix(ubuf.uSurface, ubuf.uColor, 1.0 - edge * ubuf.uEdgeClear);
    }

    if (pre) {
        fragColor = vec4(0.0);
        return;
    }

    float top = ((1.0 - smoothstep(-0.05, 0.75, ny)) * (1.0 - nx * 0.12) * ubuf.uTopRefl * 0.6 + ubuf.uTopBase) * lit;
    vec3 topDim = dim3(1.0 - vec3(1.0, 1.0, 0.72) * top);
    glass *= topDim;
    vec3 seenThrough = glass;

    glass = mix(glass, mix(ubuf.uColor, ubuf.uBlobLook.rgb, own), frostCover * step(0.5, ubuf.uTextured));

    float mirrorShare = 1.0;
    if (ubuf.uNearCount > 0.0) {
        vec3 sumLook = glass;
        float sumW = 1.0;
        float sumMirrors = 1.0;
        for (int i = 0; i < 4; i++) {
            if (float(i) >= ubuf.uNearCount) break;
            vec4 nlk = getNearLook(i);
            vec4 nt = getNearTint(i);
            vec4 nm = getNearMirror(i);
            bool clearNear = nlk.y > 0.5;
            float t = clearNear == (ubuf.uTextured > 0.5) ? nearT[i] : (clearNear ? 0.0 : min(1.0, 2.0 * nearT[i]));
            float w = t / max(1.0 - t, 1e-4);
            vec3 look = clearNear ? mix(seenThrough, nt.rgb, nt.a) : mix(ubuf.uSurface, nt.rgb, 1.0 - edge * ubuf.uEdgeClear) * topDim;
            sumLook += w * look;
            sumW += w;
            sumMirrors += w * nm.w;
        }
        glass = sumLook / sumW;
        mirrorShare = sumMirrors / sumW;
        for (int i = 0; i < 4; i++) {
            if (float(i) >= ubuf.uNearCount) break;
            mirrorShare *= 1.0 - 4.0 * nearT[i] * (1.0 - nearT[i]);
        }
    }

    float up = clamp(-dir.y, 0.0, 1.0);
    float right = clamp(dir.x, 0.0, 1.0);
    float left = clamp(-dir.x, 0.0, 1.0);
    float down = clamp(dir.y, 0.0, 1.0);
    float inner = ubuf.uInner * lit;
    float innerBand = smoothstep(bevel * -0.19, bevel * -0.024, dist);
    glass *= dim(1.0 - innerBand * (up + left * 0.6 + right * 0.3 + down * 0.15) * inner * 2.2);
    float deepBand = smoothstep(bevel * -0.73, bevel * -0.13, dist);
    glass *= dim(1.0 - deepBand * left * inner * 2.0);
    float hx = (dist + bevel * 0.45) / (bevel * 0.26);
    float ring = exp(-hx * hx);
    glass *= dim(1.0 - ring * (right * 0.9 + up * 0.5 + left * 0.4 + down * 0.3) * inner * 1.5);

    float fresnel = pow(clamp(1.0 - normal.z, 0.0, 1.0), 6.0);
    float rimW = max(ubuf.uDevicePx * 1.1, scale) * ubuf.uRimWidth;
    float rimLine = 1.0 - smoothstep(0.0, rimW * 1.6, abs(dist + rimW * 1.8));
    float fall = exp(-(ly / (30.0 * scale)) * (ly / (30.0 * scale)));
    float studio = right * right * fall * 0.9 + down * down * 0.2 + left * left * 0.55;
    float lightCos = dot(dir, lightDir);
    float facing = clamp(lightCos, 0.0, 1.0);
    float away = clamp(-lightCos, 0.0, 1.0);
    float aimed = facing * facing * 0.9 + away * away * 0.55;
    float lean = ubuf.uLightMix * 0.4;
    float rimDir = mix(studio, aimed, lean);
    float front = mix(right, facing, lean);
    float back = mix(left, away, lean);

    float into = clamp(-dist / max(mirrorShape.x, 1e-4), 0.0, 1.0);
    float lookDist = mirrorShape.y * (1.0 - into);
    vec2 rimAt = ubuf.uCenter + local - dir * dist;
    vec2 across = vec2(-dir.y, dir.x) * mirrorShape.z * 0.7;
    bool mirrors = ubuf.uMirror.x + ubuf.uMirror.y > 0.0 && into < 1.0 && ubuf.uReach > 0.0;
    float inside = min(ubuf.uHalf.x, ubuf.uHalf.y);
    vec3 seen = vec3(0.0);
    vec3 under = mirrors ? vec3(0.0) : ubuf.uSurface;
    if (ubuf.uReach > 0.0) {
        for (int i = 0; i < 3; i++) {
            float ahead = lookDist * (0.4 + 0.3 * float(i));
            vec2 at = rimAt + dir * ahead;
            seen += (around(at, mirrorShape.z) * 0.4 + around(at + across, mirrorShape.z) * 0.3 + around(at - across, mirrorShape.z) * 0.3) * ubuf.uSeen[i];
            if (mirrors) {
                vec2 below = rimAt - dir * min(ahead, inside);
                under += (around(below, mirrorShape.z) * 0.4 + around(below + across, mirrorShape.z) * 0.3 + around(below - across, mirrorShape.z) * 0.3) * ubuf.uSeen[i];
            }
        }
    } else {
        seen = ubuf.uSurface;
    }
    vec3 lies = abs(under - ubuf.uSurface);
    under = mix(ubuf.uSurface, under, smoothstep(ubuf.uUnder.x, ubuf.uUnder.y, max(max(lies.r, lies.g), lies.b)));

    float seenMax = max(max(seen.r, seen.g), seen.b);
    vec3 bounce = mix(vec3(1.0), seen / max(seenMax, 1e-3), smoothstep(0.08, 0.5, seenMax) * ubuf.uBounce.y);
    vec3 rimCol = mix(vec3(1.0), bounce, down * 0.6);
    rimCol = mix(rimCol, bounce * ubuf.uBounce.x, back * 0.85);
    glass += rimCol * (rimLine * rimDir * ubuf.uRim + fresnel * front * ubuf.uFresnel * step(0.001, ubuf.uRim)) * lit;

    vec3 differs = (seen - under) * ubuf.uSeen.w;
    float much = max(max(abs(differs.r), abs(differs.g)), abs(differs.b));
    vec3 hue = differs / max(much, 1e-4);
    much = min(much, 1.0);
    float band = pow(max(1.0 - into, 0.0), ubuf.uFall) * ubuf.uMirror.y * smoothstep(0.0, rimW * 1.8, -dist);
    float mirrorVal = min(lit * max(rimLine * ubuf.uMirror.x, band), 1.0) * much * mirrorShare;
    glass *= 1.0 - max(-hue, 0.0) * mirrorVal * ubuf.uMirror.w;
    glass += max(clamp(under + hue, 0.0, 1.0) - glass, 0.0) * mirrorVal;

    float glassL = max(dot(glass, vec3(0.2126, 0.7152, 0.0722)), 1e-4);
    float glowHere = glowAt * mix(ubuf.uGlowBlob, 1.0, lit);
    if (ubuf.uNearCount > 0.0) glowHere = glowHere * ownLight + glowNear;
    glass *= pow(glassL, 1.0 / (1.0 + glowHere)) / glassL;

    float white = ubuf.uLight.w > 0.0 ? ubuf.uLight.w * max(1.0 - length(local - ubuf.uLight.xy) / max(ubuf.uLight.z, 1e-3), 0.0) : 0.0;
    if (ubuf.uNearCount > 0.0) white = white * ownLight + lightNear;
    if (white > 0.0) glass = mix(glass, vec3(1.0), min(white, 1.0));

    glass += vec3(1.0, 0.92, 0.86) * smoothstep(0.72, 0.98, depth) * down * ubuf.uCaustic * lit;

    glass = mix(glass, lineColor, smoothstep(-lineWidth - aa, -lineWidth + aa, dist) * lineAlpha);
    if (ubuf.uOutlineWidth > 0.0) glass = mix(glass, ubuf.uOutline.rgb, smoothstep(-ubuf.uOutlineWidth - aa, -ubuf.uOutlineWidth + aa, dist) * ubuf.uOutline.a);
    if (ubuf.uBezelShine > 0.0) {
        float toLight = abs(dir.x + dir.y);
        float along = max(-dist, 0.0) / (1.22 * ubuf.uCssPx * sqrt(max(1.0, toLight)));
        if (along < 1.0) glass = mix(glass, vec3(1.0), ubuf.uBezelShine * pow(min(1.0, toLight), 1.5) * (1.0 - pow(max(along, 0.0), 1.5)));
    }
    glass = mix(glass, vec3(ubuf.uBlobLine.w), smoothstep(-ubuf.uBlobLine.x - aa, -ubuf.uBlobLine.x + aa, dist) * ubuf.uBlobLine.y * own);

    vec4 col = mix(outsideCol, vec4(clamp(glass, 0.0, 1.0), 1.0), mask * cover);
    if (ubuf.uHasFront > 0.5) {
        vec4 fg = foreground(qt_TexCoord0) * mask * cover * ubuf.uFrost * step(0.5, ubuf.uTextured);
        col = fg + col * (1.0 - fg.a);
    }
    fragColor = max(col, vec4(0.0)) * ubuf.qt_Opacity;
}
