// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-wave-renderer.ts MAIN_FRAG (MIT)
// Original Distortion Waves shader by Jakub Antalik (MIT — https://github.com/Jakubantalik/Libraries.dev)

#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D uC0;
layout(binding = 2) uniform sampler2D uC1;
layout(binding = 3) uniform sampler2D uC2;
layout(binding = 4) uniform sampler2D uR0;
layout(binding = 5) uniform sampler2D uR1;
layout(binding = 6) uniform sampler2D uR2;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 uSize;
    vec4 uF0; // ox, oy, spine, radius
    vec4 uF1; // squash, time, energy, swell
    vec4 uF2; // width, height, gravity, glow
    vec4 uF3; // clearRadius, rim, tilt, ring
    vec4 uF4; // hold, launched, hairClearRadius, spare

    float uContent;
    float uRevealed;
    float uLens;
    float uLive;
    float uSame;
    float uRound;
    float uFloor;
    float uRelease;
    float uAmplitude;
    float uLensWidth;
    float uAberration;
    float uBlur;
    float uBlurAhead;
    float uBlurBehind;
    float uNear;

    vec3 uPal0;
    vec3 uPal1;
    vec3 uPal2;
    vec3 uPal3;
    vec3 uPal4;
    vec3 uPal5;
    vec3 uPal6;
    vec3 uPal7;
    vec3 uPal8;
    float uPalCount;
    vec3 uAhead;
    vec3 uBehind;

    float uLead;
    float uTail;
    float uStrength;
    float uRimWidth;
    float uRimSoftness;
    float uCorner;
    float uUneven;
    float uPulse;
    float uHairW;
    float uHairO;
    float uHairWhite;
    float uLight;

    vec3 uLump0;
    vec3 uLump1;
    vec3 uLump2;
    vec3 uLump3;
    vec3 uLump4;
    vec3 uLump5;
    vec3 uLump6;
} ubuf;

const float coverZone = 60.0;
const float PI = 3.14159265;

struct Field { float d; vec2 n; vec2 q; vec2 raw; float g; };

vec3 getPal(int i) {
    if (i == 0) return ubuf.uPal0;
    if (i == 1) return ubuf.uPal1;
    if (i == 2) return ubuf.uPal2;
    if (i == 3) return ubuf.uPal3;
    if (i == 4) return ubuf.uPal4;
    if (i == 5) return ubuf.uPal5;
    if (i == 6) return ubuf.uPal6;
    if (i == 7) return ubuf.uPal7;
    return ubuf.uPal8;
}

vec3 getLump(int i) {
    if (i == 0) return ubuf.uLump0;
    if (i == 1) return ubuf.uLump1;
    if (i == 2) return ubuf.uLump2;
    if (i == 3) return ubuf.uLump3;
    if (i == 4) return ubuf.uLump4;
    if (i == 5) return ubuf.uLump5;
    return ubuf.uLump6;
}

float heldAt(vec2 p) {
    if (ubuf.uF4.x <= 0.0) return 1.0;
    return smoothstep(ubuf.uF4.x * 0.9, ubuf.uF4.x * 1.8, length(p - ubuf.uF0.xy));
}

Field fieldAt(vec2 p) {
    vec2 raw = p - ubuf.uF0.xy;
    float cs = cos(ubuf.uF3.z), sn = sin(ubuf.uF3.z);
    vec2 q = vec2(cs * raw.x + sn * raw.y, -sn * raw.x + cs * raw.y);
    float spine = ubuf.uF0.z, radius = ubuf.uF0.w, squash = ubuf.uF1.x, time = ubuf.uF1.y, swell = ubuf.uF1.w;
    float mx = q.x * squash;
    vec2 v = vec2(max(abs(mx) - spine, 0.0), q.y);
    float l = max(length(v), 1e-3);
    vec2 grad = vec2(v.x * sign(q.x) * squash, v.y) / l;
    float g = max(length(grad), 1e-3);
    float bend;
    if (ubuf.uF3.w > 0.5) {
        float a = atan(q.y, q.x);
        bend = 0.62 * sin(2.0 * a + time * 1.1) + 0.38 * sin(3.0 * a - time * 1.5 + 1.7);
    } else {
        float s = mx * 0.0058;
        bend = 0.62 * sin(s + time * 1.1) + 0.38 * sin(s * 2.1 - time * 1.5 + 1.7);
    }
    vec2 n = grad / g;
    Field o;
    o.d = (l - radius) / g + swell * bend;
    o.n = vec2(cs * n.x - sn * n.y, sn * n.x + cs * n.y);
    o.q = q;
    o.raw = raw;
    o.g = g;
    return o;
}

vec3 side(int which, vec2 s, float tn, float tf) {
    vec2 uv = clamp(s, vec2(0.5), ubuf.uSize - 0.5) / ubuf.uSize;
    vec3 col = which == 0 ? textureLod(uC0, uv, 0.0).rgb : textureLod(uR0, uv, 0.0).rgb;
    if (tn > 0.0) {
        vec3 nb = which == 0 ? textureLod(uC1, uv, 0.0).rgb : textureLod(uR1, uv, 0.0).rgb;
        col = mix(col, nb, tn);
    }
    if (tf > 0.0) {
        vec3 fb = which == 0 ? textureLod(uC2, uv, 0.0).rgb : textureLod(uR2, uv, 0.0).rgb;
        col = mix(col, fb, tf);
    }
    return col;
}

const vec3 spectrum[5] = vec3[5](
    vec3(0.571, 0.0, 0.0), vec3(0.343, 0.206, 0.0), vec3(0.086, 0.588, 0.086), vec3(0.0, 0.206, 0.343), vec3(0.0, 0.0, 0.571)
);

vec3 lensed(int which, vec2 s, vec2 split, float tn, float tf) {
    if (dot(split, split) < 0.0625) {
        return side(which, s, tn, tf);
    }
    vec3 o = vec3(0.0);
    for (int i = 0; i < 5; i++) {
        float along = float(i) / 4.0 * 2.0 - 1.0;
        o += side(which, s + split * along, tn, tf) * spectrum[i];
    }
    return o;
}

float continuousRectSDF(vec2 p, vec2 halfSize, float radius) {
    float a = min(radius * 1.528665, min(halfSize.x, halfSize.y));
    vec2 q = abs(p) - (halfSize - a);
    if (q.x <= 0.0 || q.y <= 0.0) return max(abs(p.x) - halfSize.x, abs(p.y) - halfSize.y);
    const float n = 3.26;
    vec2 u = q / max(a, 1e-4);
    float norm = pow(pow(u.x, n) + pow(u.y, n), 1.0 / n);
    vec2 gg = pow(u / max(norm, 1e-4), vec2(n - 1.0));
    return (norm - 1.0) * a / max(length(gg), 1e-3);
}

float edgeSDF(vec2 p, vec2 halfSize, float radius) {
    if (ubuf.uRound < 0.5) return continuousRectSDF(p, halfSize, radius);
    float r = min(radius, min(halfSize.x, halfSize.y));
    vec2 q = abs(p) - (halfSize - r);
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec2 perimeterAt(vec2 p, vec2 halfSize, float r) {
    float ex = max(halfSize.x - r, 0.0);
    float ey = max(halfSize.y - r, 0.0);
    float arc = 0.5 * PI * r;
    float P = 4.0 * (ex + ey + arc);
    float ax = abs(p.x), ay = abs(p.y);
    if (ax > ex && ay > ey) {
        vec2 v = p - vec2(sign(p.x) * ex, sign(p.y) * ey);
        float a, base;
        if (p.x >= 0.0 && p.y < 0.0) { a = atan(v.x, -v.y); base = ex; }
        else if (p.x >= 0.0) { a = atan(v.y, v.x); base = ex + arc + 2.0 * ey; }
        else if (p.y >= 0.0) { a = atan(-v.x, v.y); base = 3.0 * ex + 2.0 * arc + 2.0 * ey; }
        else { a = atan(-v.y, -v.x); base = 3.0 * ex + 3.0 * arc + 4.0 * ey; }
        return vec2(base + r * clamp(a, 0.0, 0.5 * PI), P);
    }
    bool sideHit = ax > ex ? true : (ay > ey ? false : (halfSize.x - ax) < (halfSize.y - ay));
    if (sideHit) return vec2(p.x >= 0.0 ? ex + arc + (p.y + ey) : 3.0 * ex + 3.0 * arc + 2.0 * ey + (ey - p.y), P);
    return vec2(p.y < 0.0 ? (p.x >= 0.0 ? p.x : P + p.x) : ex + 2.0 * arc + 2.0 * ey + (ex - p.x), P);
}

float rimThickness(float s, float P) {
    float t = 0.08;
    for (int i = 0; i < 7; i++) {
        vec3 lump = getLump(i);
        float ds = s - lump.x;
        ds -= P * floor(ds / max(P, 1.0) + 0.5);
        float k = ds / max(lump.y, 1.0);
        t += lump.z * exp(-k * k);
    }
    return t / 1.0498;
}

float dither(vec2 p) { return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715)))) - 0.5; }

vec3 paletteAt(float u) {
    int count = max(int(ubuf.uPalCount + 0.5), 1);
    float x = fract(u) * float(count);
    int i = min(int(x), count - 1);
    int j = i + 1 == count ? 0 : i + 1;
    float m = fract(x);
    m = m * m * (3.0 - 2.0 * m);
    return mix(getPal(i), getPal(j), m);
}

vec3 oklabToSRGB(vec3 c) {
    float l = c.x + 0.3963377774 * c.y + 0.2158037573 * c.z;
    float m = c.x - 0.1055613458 * c.y - 0.0638541728 * c.z;
    float s = c.x - 0.0894841775 * c.y - 1.2914855480 * c.z;
    l = l * l * l; m = m * m * m; s = s * s * s;
    vec3 lin = clamp(vec3(
        4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    ), 0.0, 1.0);
    return mix(12.92 * lin, 1.055 * pow(lin, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), lin));
}

void main() {
    vec2 p = qt_TexCoord0 * ubuf.uSize;

    if (ubuf.uLive < 0.5) {
        vec3 base = ubuf.uRevealed > 0.5 ? textureLod(uR0, qt_TexCoord0, 0.0).rgb : textureLod(uC0, qt_TexCoord0, 0.0).rgb;
        fragColor = vec4(base, 1.0) * ubuf.qt_Opacity;
        return;
    }

    Field w = fieldAt(p);
    float energy = ubuf.uF1.z, gravity = ubuf.uF2.z;
    float held = heldAt(p);

    vec2 s = p;
    vec2 split = vec2(0.0);
    if (ubuf.uLens > 0.5) {
        float u = w.d / max(ubuf.uLensWidth * (w.d > 0.0 ? 0.85 : 1.5), 1e-3);
        float lift = exp(-u * u);
        float r = max(length(w.raw), 1.0);
        vec2 swollen = w.n * energy * ubuf.uAmplitude * lift * held;
        vec2 inward = w.raw / r;
        s = p - swollen + inward * gravity * exp(-r / 900.0) * held;
        split = (swollen - inward * gravity * exp(-r / 240.0) * held) * ubuf.uAberration;
    }

    float bu = w.d / max(w.d > 0.0 ? ubuf.uBlurAhead : ubuf.uBlurBehind, 1e-3);
    float radius = energy * ubuf.uBlur * exp(-bu * bu) * held;
    float tn = clamp(radius / max(ubuf.uNear, 1e-3), 0.0, 1.0);
    tn = tn * tn * (3.0 - 2.0 * tn);
    float tf = clamp((radius - ubuf.uNear) / max(ubuf.uBlur - ubuf.uNear, 1e-3), 0.0, 1.0);
    tf = tf * tf * (3.0 - 2.0 * tf);

    float cover = 1.0;
    if (ubuf.uContent > 0.5 && ubuf.uF4.y > 0.5) cover = smoothstep(-coverZone, coverZone, w.d);
    if (ubuf.uContent < 0.5) cover = 0.0;

    float own = ubuf.uFloor;
    if (own < 1.0) {
        float moved = max(smoothstep(0.03, 0.4, length(s - p)), smoothstep(0.03, 0.4, length(split)));
        own = max(own, max(moved, smoothstep(0.0, 0.6, radius)));
        float kept = ubuf.uRelease > 0.0 ? smoothstep(-ubuf.uRelease - 40.0, -ubuf.uRelease, w.d) : 1.0;
        if (ubuf.uSame < 0.5 && ubuf.uContent > 0.5) own = max(own, (1.0 - smoothstep(0.9, 1.0, cover)) * kept);
    }

    vec3 col = vec3(0.0);
    if (own > 0.0) {
        if (ubuf.uSame > 0.5) {
            col = lensed(0, s, split, tn, tf);
        } else {
            bool showRevealed = ubuf.uRevealed > 0.5 && w.d <= coverZone + 6.0 && cover < 1.0;
            if (showRevealed) col = lensed(1, s, split, tn, tf);
            if (cover > 0.0) col = mix(col, lensed(0, s, split, tn, tf), cover);
        }
    }

    float d = w.d, time = ubuf.uF1.y, glow = ubuf.uF2.w, rim = ubuf.uF3.y;
    vec2 c = p - ubuf.uSize * 0.5;
    float inset = max(-edgeSDF(c, ubuf.uSize * 0.5, ubuf.uCorner), 0.0);
    bool nearEdge = rim > 0.0 && inset < max(ubuf.uRimWidth * 2.2 * (1.0 + 1.9 * ubuf.uUneven), ubuf.uHairW * 0.5 + 0.75);
    if (glow <= 0.0 && !nearEdge) {
        fragColor = vec4((col + dither(p) / 255.0) * own, own) * ubuf.qt_Opacity;
        return;
    }

    bool ring = ubuf.uF3.w > 0.5;
    float turn = atan(w.q.y, w.q.x);
    float along = w.q.x * 0.0068;
    float lobes = ring
        ? 0.5 + 0.5 * sin(2.0 * turn + time * 1.4) * cos(turn - time * 0.7 + 1.2)
        : 0.5 + 0.5 * sin(along * 1.3 + time * 1.4) * cos(along * 0.6 - time * 0.7 + 1.2);
    float bandA = 0.0;
    if (glow > 0.0 && d < ubuf.uLead) {
        if (d >= 0.0) {
            float k = 1.0 - d / ubuf.uLead;
            bandA = k * k * k * (k * (k * 6.0 - 15.0) + 10.0);
        } else {
            bandA = pow(1.0 - clamp(-d / (ubuf.uTail * mix(0.6, 1.3, lobes)), 0.0, 1.0), 2.3);
        }
        bandA *= glow * ubuf.uStrength * mix(0.6, 1.0, exp(-inset / 140.0)) * held;
    }

    float aroundA = atan(c.y / max(ubuf.uSize.y, 1.0), c.x / max(ubuf.uSize.x, 1.0));
    float rimA = 0.0;
    float hairA = 0.0;
    float shimmer = 0.5;
    if (nearEdge) {
        vec2 edge = perimeterAt(c, ubuf.uSize * 0.5, ubuf.uCorner);
        float thickness = 1.0;
        if (ubuf.uUneven > 0.0) thickness = max(1.0 + (rimThickness(edge.x, edge.y) - 1.0) * ubuf.uUneven, 0.04);
        float hk = inset / max(ubuf.uRimWidth * thickness, 1e-3);
        float hug = exp(-hk * hk);
        float reached = 1.0 - smoothstep(-ubuf.uLead * 0.7, ubuf.uLead * 0.5, d);
        float kept = smoothstep(-ubuf.uRimSoftness, ubuf.uRimSoftness, d + (ubuf.uF0.w - ubuf.uF3.x) / w.g);
        shimmer = 0.5 + 0.5 * sin(time * 3.4 - edge.x / max(edge.y, 1.0) * 4.0 * PI);
        rimA = hug * reached * kept * rim * mix(1.0, 0.7 + 0.3 * shimmer, ubuf.uPulse);
        if (ubuf.uHairW > 0.0) {
            float line = 1.0 - smoothstep(ubuf.uHairW * 0.5, ubuf.uHairW * 0.5 + 0.75, inset);
            float hairKept = smoothstep(-ubuf.uRimSoftness, ubuf.uRimSoftness, d + (ubuf.uF0.w - ubuf.uF4.z) / w.g);
            hairA = line * reached * hairKept * rim * ubuf.uHairO
                * mix(0.5, 1.0, smoothstep(0.1, 1.5, thickness))
                * mix(1.0, 0.55 + 0.45 * shimmer, ubuf.uPulse);
        }
    }

    float a = 1.0 - (1.0 - bandA) * (1.0 - rimA);
    float total = 1.0 - (1.0 - a) * (1.0 - hairA);
    if (total <= 0.0005) {
        fragColor = vec4((col + dither(p) / 255.0) * own, own) * ubuf.qt_Opacity;
        return;
    }

    float flow = 0.62 + (ring ? turn / (2.0 * PI) : along * 0.2) + time * 0.13 + d * 0.0015 + (ring ? 0.0 : 0.05 * sin(w.q.y * 0.009 + time));
    vec3 lab = paletteAt(flow);
    lab = mix(lab, ubuf.uAhead, 0.5 * exp(-pow(abs((d - 30.0) / 50.0), 2.0)));
    lab = mix(lab, ubuf.uBehind, 0.5 * exp(-pow(abs((d + 84.0) / 72.0), 2.0)));
    lab.yz *= 1.22;
    lab = mix(lab, vec3(0.99, 0.0, 0.0), 0.7 * (1.0 - ubuf.uLight) * exp(-pow(abs((d + 8.0) / 26.0), 2.0)));
    vec3 rimLab = paletteAt(aroundA / (2.0 * PI) + time * (0.12 + 0.25 * ubuf.uPulse) + inset * 0.0012);
    rimLab.yz *= 1.1;
    lab = mix(lab, rimLab, rimA / (rimA + bandA + 1e-4));
    vec3 rgb = oklabToSRGB(lab);
    if (hairA > 0.0) {
        vec3 hair = mix(oklabToSRGB(rimLab), mix(vec3(1.0), vec3(0.05), ubuf.uLight), ubuf.uHairWhite * (0.5 + 0.5 * shimmer));
        rgb = (rgb * a * (1.0 - hairA) + hair * hairA) / total;
    }
    float noise = dither(p) * 2.0 / 255.0;
    float over = clamp(total + noise, 0.0, 1.0);
    fragColor = vec4(col * own * (1.0 - over) + clamp(rgb + noise, 0.0, 1.0) * over, 1.0 - (1.0 - own) * (1.0 - over)) * ubuf.qt_Opacity;
}
