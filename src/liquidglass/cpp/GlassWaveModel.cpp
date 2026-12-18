// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported verbatim from bilalgursen/liquid-glass (glass-wave-model.ts), MIT License

#include "GlassWaveModel.h"
#include "GlassSpring.h"

#include <algorithm>
#include <array>
#include <cmath>

namespace {

constexpr double PI = 3.14159265358979323846;
constexpr double COVER_ZONE = 60.0;
constexpr double ARC_SQUASH = 1.4;
constexpr double RELEASE_WINDOW = 0.22;
constexpr double GATHERED_GLOW = 0.5;
constexpr double OVERSHOOT = 100.0;
constexpr double SETTLE_START = 0.2;
constexpr double SETTLE_END = 0.55;

struct RGB {
    double r, g, b;
};

QVector3D toOklab(RGB c)
{
    auto lin = [](double v) {
        const double x = v / 255.0;
        return x <= 0.04045 ? (x / 12.92) : std::pow((x + 0.055) / 1.055, 2.4);
    };
    const double r = lin(c.r);
    const double g = lin(c.g);
    const double b = lin(c.b);
    const double l = std::cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const double m = std::cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const double s = std::cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    return QVector3D(
        static_cast<float>(0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s),
        static_cast<float>(1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s),
        static_cast<float>(0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s)
    );
}

double fract(double v)
{
    return v - std::floor(v);
}

double lumpHash(int i, double a, double b)
{
    return fract(std::sin(static_cast<double>(i) * a + b) * 43758.5453);
}

double pHash(int i, int n, double salt)
{
    return fract(std::sin(static_cast<double>(i) * 12.9898 + static_cast<double>(n) * 78.233 + salt * 37.719) * 43758.5453);
}

} // namespace

GlassWaveModel::GlassWaveModel(QObject *parent)
    : QObject(parent)
{
    rebuildStyle();
    evaluate();
}

void GlassWaveModel::setFrom(const QString &f)
{
    if (m_from == f) return;
    m_from = f;
    rebuildStyle();
    evaluate();
    emit configChanged();
}

void GlassWaveModel::setPaletteName(const QString &p)
{
    if (m_paletteName == p) return;
    m_paletteName = p;
    rebuildStyle();
    evaluate();
    emit configChanged();
}

void GlassWaveModel::setCustomColors(const QVariantList &colors)
{
    if (m_customColors == colors) return;
    m_customColors = colors;
    rebuildStyle();
    evaluate();
    emit configChanged();
}

void GlassWaveModel::setLightSurface(bool l)
{
    if (m_lightSurface == l) return;
    m_lightSurface = l;
    rebuildStyle();
    evaluate();
    emit configChanged();
}

void GlassWaveModel::setWidth(double w)
{
    if (qFuzzyCompare(m_width, w)) return;
    m_width = std::max(1.0, w);
    evaluate();
    emit sizeChanged();
}

void GlassWaveModel::setHeight(double h)
{
    if (qFuzzyCompare(m_height, h)) return;
    m_height = std::max(1.0, h);
    evaluate();
    emit sizeChanged();
}

void GlassWaveModel::setSourceRect(const QRectF &r)
{
    if (m_sourceRect == r) return;
    m_sourceRect = r;
    evaluate();
    emit configChanged();
}

void GlassWaveModel::setProgress(double p)
{
    const double clamped = LiquidGlass::clampd(p);
    if (qFuzzyCompare(m_progress, clamped)) return;
    m_progress = clamped;
    evaluate();
    emit progressChanged();
}

void GlassWaveModel::rebuildStyle()
{
    const bool center = (m_from == QStringLiteral("center"));
    const bool horizontal = (m_from == QStringLiteral("left") || m_from == QStringLiteral("right"));
    m_type = center ? 2 : (horizontal ? 1 : 0);

    // Base style (DistortionWaveStyle defaults)
    m_anticipation = center ? 0.25 : 0.5;
    m_travel = center ? 3.43 : 2.28;
    m_launchGap = 0.0;
    m_linger = -0.35;
    m_rimFade = center ? 2.51 : 3.03;
    m_pull = center ? 14.4 : 24.0;
    m_inhale = center ? 33.6 : 56.0;
    m_gatherGlow = center ? 0.0 : 0.33;
    m_gatherDots = center ? 0.0 : 1.0;
    double amplitude = center ? 20.4 : 34.0;
    double lensWidth = center ? 90.0 : 150.0;
    double aberration = center ? 0.0 : 0.78;
    m_swell = center ? 13.2 : 22.0;
    double blur = center ? 10.8 : 18.0;
    double blurAhead = center ? 54.0 : 90.0;
    double blurBehind = center ? 144.0 : 240.0;
    double lead = center ? 78.0 : 130.0;
    double tail = center ? 180.0 : 300.0;
    double strength = center ? 0.6 : 0.92;
    double rimWidth = 14.0;
    double rimStrength = center ? 0.6 : 0.82;
    double rimSoftness = center ? 205.8 : 343.0;
    double corner = center ? 48.0 : 62.0;
    double hairlineOpacity = 0.9;
    m_hairlineLinger = center ? 0.96 : 0.47;
    m_hairlineFade = 3.0;
    m_particleCount = center ? 89 : 64;
    m_particleSize = 1.8;
    m_particleReach = center ? 90.0 : 150.0;
    m_particleFlight = center ? 18.0 : 30.0;
    m_particleGap = center ? 11.0 : 24.0;
    m_particleLife = center ? 3.93 : 2.19;
    m_particleSpread = center ? 0.64 : 1.0;

    // Palette lookup
    std::vector<RGB> colors;
    RGB ahead{255, 122, 182};
    RGB behind{90, 190, 255};
    bool isMono = false;

    if (!m_customColors.isEmpty()) {
        for (const QVariant &v : std::as_const(m_customColors)) {
            const QColor qc = v.value<QColor>();
            if (qc.isValid()) {
                colors.push_back({qc.redF() * 255.0, qc.greenF() * 255.0, qc.blueF() * 255.0});
            }
        }
        if (!colors.empty()) {
            ahead = colors.back();
            behind = colors.front();
        }
    }

    if (colors.empty()) {
        const QString p = m_paletteName.toLower();
        if (p == QStringLiteral("green")) {
            colors = m_lightSurface
                ? std::vector<RGB>{{53,186,0},{40,160,60},{0,196,110},{90,210,40},{0,150,70},{60,200,120},{70,180,20}}
                : std::vector<RGB>{{53,186,0},{140,235,90},{0,196,110},{190,250,130},{40,160,60},{110,225,160},{90,210,40}};
            ahead = m_lightSurface ? RGB{53,186,0} : RGB{196,255,120};
            behind = RGB{0,150,70};
        } else if (p == QStringLiteral("ocean")) {
            colors = m_lightSurface
                ? std::vector<RGB>{{40,120,255},{20,80,200},{60,150,255},{0,140,220},{30,70,220},{90,130,255},{0,160,230}}
                : std::vector<RGB>{{40,120,255},{90,200,255},{20,80,200},{120,230,240},{60,150,255},{150,180,255},{0,180,220}};
            ahead = m_lightSurface ? RGB{60,150,255} : RGB{150,230,255};
            behind = RGB{30,70,220};
        } else if (p == QStringLiteral("sunset")) {
            colors = m_lightSurface
                ? std::vector<RGB>{{255,140,60},{255,90,120},{240,150,40},{240,70,90},{255,120,80},{220,90,200},{235,100,60}}
                : std::vector<RGB>{{255,140,60},{255,90,120},{255,200,80},{240,70,90},{255,170,120},{220,90,200},{255,120,80}};
            ahead = m_lightSurface ? RGB{255,140,60} : RGB{255,220,120};
            behind = RGB{200,60,160};
        } else if (p == QStringLiteral("mono")) {
            isMono = true;
            colors = m_lightSurface
                ? std::vector<RGB>{{150,154,162},{120,124,134},{175,178,186},{105,109,118},{140,144,152},{165,168,176},{128,132,140}}
                : std::vector<RGB>{{240,240,245},{200,205,215},{255,255,255},{170,175,190},{225,228,235},{190,195,205},{245,245,250}};
            ahead = m_lightSurface ? RGB{175,178,186} : RGB{255,255,255};
            behind = m_lightSurface ? RGB{100,104,112} : RGB{160,165,180};
        } else {
            colors = m_lightSurface
                ? std::vector<RGB>{{255,186,0},{70,160,255},{180,40,230},{235,90,150},{255,140,80},{120,110,255},{40,190,220}}
                : std::vector<RGB>{{255,201,21},{126,196,255},{180,40,230},{235,100,160},{255,176,122},{154,160,255},{127,217,238}};
            ahead = m_lightSurface ? RGB{235,90,150} : RGB{255,122,182};
            behind = m_lightSurface ? RGB{70,160,255} : RGB{90,190,255};
        }
    }

    if (m_lightSurface) {
        constexpr double lightCol = 0.6;
        constexpr double lightBlur = 0.35;
        constexpr double lightTrail = 0.5;
        strength *= lightCol;
        rimStrength *= lightCol;
        hairlineOpacity = isMono ? 0.0 : (hairlineOpacity * lightCol);
        m_gatherGlow *= lightCol;
        blur *= lightBlur;
        blurBehind *= lightTrail;
    }

    m_uAmplitude = static_cast<float>(amplitude);
    m_uLensWidth = static_cast<float>(lensWidth);
    m_uAberration = static_cast<float>(aberration);
    m_uBlur = static_cast<float>(blur);
    m_uBlurAhead = static_cast<float>(blurAhead);
    m_uBlurBehind = static_cast<float>(blurBehind);
    m_uLead = static_cast<float>(lead);
    m_uTail = static_cast<float>(tail);
    m_uStrength = static_cast<float>(strength);
    m_uRimWidth = static_cast<float>(rimWidth);
    m_uRimSoftness = static_cast<float>(rimSoftness);
    m_uCorner = static_cast<float>(corner);
    m_uUneven = 1.0f;
    m_uPulse = 0.6f;
    m_uHairW = 1.5f;
    m_uHairO = static_cast<float>(hairlineOpacity);
    m_uHairWhite = 0.95f;

    // SWEEP speed: 1.3x faster overall duration for crisp UI transitions
    const double rawDur = m_anticipation + std::max({m_travel * 0.6, m_linger + m_rimFade, m_linger + m_hairlineLinger + m_hairlineFade, m_particleLife});
    m_duration = rawDur;

    const int palCount = std::min(9, static_cast<int>(colors.size()));
    m_uPalCount = static_cast<float>(palCount);
    for (int i = 0; i < 9; ++i) {
        m_uPal[i] = i < palCount ? toOklab(colors[static_cast<size_t>(i)]) : QVector3D();
    }
    m_uAhead = toOklab(ahead);
    m_uBehind = toOklab(behind);

    m_particles.clear();
    m_particles.reserve(static_cast<size_t>(m_particleCount));
    for (int k = 0; k < m_particleCount; ++k) {
        const int i = k + 1;
        auto scatter = [i](double step) {
            return std::fmod(static_cast<double>(i) * step, 1.0);
        };
        const double small = scatter(0.5497004779);
        ParticleDef pd;
        pd.index = i;
        pd.column = (scatter(0.7548776662) * 2.0 - 1.0) * 0.92;
        pd.heading = scatter(0.7548776662) * 2.0 * PI;
        pd.pace = 0.35 + 0.72 * std::sqrt(scatter(0.8191725134));
        pd.drift = 15.0 + 50.0 * scatter(0.6710436067);
        pd.sway = 3.0 + 11.0 * scatter(0.4142135624);
        pd.swayRate = 2.5 + 3.5 * scatter(0.7320508076);
        pd.twinkleRate = 8.0 + 12.0 * scatter(0.2360679775);
        pd.phase = scatter(0.6180339887) * 2.0 * PI;
        pd.life = m_particleLife * (0.4 + 0.6 * scatter(0.6457513111));
        pd.size = m_particleSize * (0.55 + 0.45 * small * small);
        pd.brightness = 0.3 + 0.7 * scatter(0.6055512755);
        pd.hop = 0.16 + 0.14 * scatter(0.1231056256);
        pd.hopOffset = scatter(0.472135955);
        m_particles.push_back(pd);
    }
}

void GlassWaveModel::evaluate()
{
    using namespace LiquidGlass;

    const double w = m_width;
    const double h = m_height;
    QRectF src = m_sourceRect;
    if (!src.isValid() || src.isEmpty()) {
        if (m_from == QStringLiteral("bottom")) {
            src = QRectF(0.0, h - 1.0, w, 1.0);
        } else if (m_from == QStringLiteral("left")) {
            src = QRectF(0.0, 0.0, 1.0, h);
        } else if (m_from == QStringLiteral("right")) {
            src = QRectF(w - 1.0, 0.0, 1.0, h);
        } else if (m_from == QStringLiteral("center")) {
            src = QRectF(w * 0.5 - 32.0, h * 0.5 - 32.0, 64.0, 64.0);
        } else {
            src = QRectF(0.0, 0.0, w, 1.0);
        }
    }

    const double t = m_progress * m_duration;
    const double sinceLaunch = t - m_anticipation;
    const double gathered = smoothstepd(0.0, std::max(m_anticipation, 0.001), t);
    const double x = clampd(sinceLaunch / m_travel);
    const double moved = bezierSolve(0.22, 1.0, 0.36, 1.0, x);

    const bool ring = (m_type == 2);
    const bool sideways = (m_type == 1);
    const double fullSquash = ring ? 1.0 : ARC_SQUASH;
    const double midX = src.x() + src.width() * 0.5;
    const double midY = src.y() + src.height() * 0.5;
    const double startRadius = std::min(src.width(), src.height()) * 0.5;
    const double length = sideways ? src.height() : src.width();
    const double startSpine = ring ? 0.0 : std::max(0.0, length * 0.5 - startRadius);
    const double turned = sideways ? (PI * 0.5) : 0.0;

    const double opening = smoothstepd(0.0, 0.45, moved);
    const double cs = std::cos(turned);
    const double sn = std::sin(turned);
    double reach = 0.0;
    for (int i = 0; i < 4; ++i) {
        const double dx = ((i & 1) ? w : 0.0) - midX;
        const double dy = ((i & 2) ? h : 0.0) - midY;
        reach = std::max(reach, std::hypot((cs * dx + sn * dy) * fullSquash, -sn * dx + cs * dy));
    }

    const double crossed = reach + (m_swell + COVER_ZONE) * fullSquash;
    const double settling = 1.0 - smoothstepd(SETTLE_START, SETTLE_END, x);
    const double launchRadius = startRadius + std::max(m_launchGap, 0.0);
    const double radius = sinceLaunch < 0.0
        ? (launchRadius + m_inhale * (1.0 - gathered))
        : (launchRadius + (crossed + OVERSHOOT - launchRadius) * moved);
    const double gatheredGlow = std::min(GATHERED_GLOW * std::max(m_gatherGlow, 0.0), 1.0);
    const double clearStart = startRadius - m_uRimSoftness;
    const double clearEnd = reach + (m_uRimSoftness + m_swell) * fullSquash;

    const double rimEase = bezierSolve(0.42, 0.0, 0.58, 1.0, clampd((sinceLaunch - m_linger) / std::max(m_rimFade, 0.01)));
    const double hairEase = bezierSolve(0.42, 0.0, 0.58, 1.0, clampd((sinceLaunch - m_linger - m_hairlineLinger) / std::max(m_hairlineFade, 0.01)));

    const double ox = midX;
    const double oy = midY;
    const double spine = startSpine * (1.0 - opening);
    const double squash = 1.0 + (fullSquash - 1.0) * smoothstepd(0.0, 0.5, moved);
    const double energy = smoothstepd(0.0, 0.05, x) * settling;
    const double swellVal = m_swell * smoothstepd(0.0, 0.3, moved);
    const double gravity = m_pull * gathered * (1.0 - smoothstepd(0.0, RELEASE_WINDOW, sinceLaunch));
    const double glow = sinceLaunch < 0.0
        ? (gatheredGlow * gathered)
        : (gatheredGlow + (1.0 - gatheredGlow) * smoothstepd(0.0, 0.07, x)) * settling;
    const double clearRadius = clearStart + (clearEnd - clearStart) * rimEase;
    const double hairClearRadius = clearStart + (clearEnd - clearStart) * hairEase;
    const double rim = m_uStrength > 0.0f ? (0.82 * (m_lightSurface ? 0.6 : 1.0) * (ring ? 0.6 / 0.82 : 1.0) * smoothstepd(0.0, 0.1, x) * (1.0 - smoothstepd(0.9, 1.0, m_progress))) : 0.0;
    const double sparkle = smoothstepd(0.0, std::max(m_anticipation, 0.001) * 0.35, t);
    const double flying = std::max(sinceLaunch, 0.0);
    const bool launched = sinceLaunch > 0.0;
    const double hold = ring ? startRadius : 0.0;

    m_uF[0] = QVector4D(static_cast<float>(ox), static_cast<float>(oy), static_cast<float>(spine), static_cast<float>(radius));
    m_uF[1] = QVector4D(static_cast<float>(squash), static_cast<float>(t), static_cast<float>(energy), static_cast<float>(swellVal));
    m_uF[2] = QVector4D(static_cast<float>(w), static_cast<float>(h), static_cast<float>(gravity), static_cast<float>(glow));
    m_uF[3] = QVector4D(static_cast<float>(clearRadius), static_cast<float>(rim), static_cast<float>(turned), ring ? 1.0f : 0.0f);
    m_uF[4] = QVector4D(static_cast<float>(hold), launched ? 1.0f : 0.0f, static_cast<float>(hairClearRadius), 0.0f);

    // Perimeter rim lumps
    const double ex = std::max(w * 0.5 - m_uCorner, 0.0);
    const double ey = std::max(h * 0.5 - m_uCorner, 0.0);
    const double perim = 4.0 * (ex + ey + 0.5 * PI * m_uCorner);
    for (int i = 0; i < 7; ++i) {
        const double a = lumpHash(i, 12.9898, 1.3);
        const double b = lumpHash(i, 78.233, 4.1);
        const double c = lumpHash(i, 39.425, 2.7);
        const double centre = (perim * (i + 0.35 * a)) / 7.0 + t * (-22.0 + 44.0 * b) * (1.0 + 2.0 * m_uPulse);
        const double len = (perim / 7.0) * (0.2 + 0.25 * c);
        const double breath = (0.25 + 0.3 * m_uPulse) * std::sin(t * (1.1 + 1.2 * a) * (1.0 + m_uPulse) + i * 2.4);
        m_uLumps[static_cast<size_t>(i)] = QVector3D(
            static_cast<float>(centre),
            static_cast<float>(len),
            static_cast<float>((0.2 + 2.6 * b) * (1.0 + breath))
        );
    }

    // Sparkle particle spots
    m_spots.resize(m_particles.size());
    constexpr double FAN = 0.22;
    constexpr double BOW = 0.3;
    const double spread = clampd(m_particleSpread);
    for (size_t k = 0; k < m_particles.size(); ++k) {
        const auto &p = m_particles[k];
        const double twinkle = 0.5 + 0.5 * std::sin(t * p.twinkleRate + p.phase);
        const double glint = p.brightness * (0.7 + 0.3 * twinkle);
        ParticleSpot &out = m_spots[k];
        out.size = static_cast<float>(p.size);

        if (!launched) {
            const double hops = t / p.hop + p.hopOffset;
            const int count = static_cast<int>(std::floor(hops));
            const double along = hops - count;
            const double hopping = smoothstepd(0.0, 0.25, along) * (1.0 - smoothstepd(0.55, 1.0, along));
            const double ending = 1.0 - smoothstepd(m_anticipation * 0.75, m_anticipation, t);
            const double a = sparkle * hopping * ending * glint * m_gatherDots;
            if (ring) {
                const double ang = pHash(p.index, count, 1.0) * 2.0 * PI;
                const double nearest = startRadius + m_particleGap + m_particleFlight;
                const double away = nearest + std::max(m_particleReach - nearest, 0.0) * pHash(p.index, count, 2.0);
                const double d = away - m_particleFlight * along * along;
                out.x = static_cast<float>(midX + std::cos(ang) * d);
                out.y = static_cast<float>(midY + std::sin(ang) * d);
                out.a = static_cast<float>(a);
            } else {
                const double half = length * 0.5;
                const double face = (sideways ? src.width() : src.height()) * 0.5;
                const double px = (pHash(p.index, count, 1.0) * 2.0 - 1.0) * (half + 24.0);
                const double nearest = m_particleGap + m_particleFlight;
                const double away = nearest + std::max(m_particleReach - nearest, 0.0) * pHash(p.index, count, 2.0);
                const double far = face + away;
                const double landing = std::clamp(px, -half + startRadius, half - startRadius);
                const double sx = sideways ? (midX + far) : (midX + px);
                const double sy = sideways ? (midY + px) : (midY - far);
                const double dx = (sideways ? (midX + face) : (midX + landing)) - sx;
                const double dy = (sideways ? (midY + landing) : (midY - face)) - sy;
                const double len = std::max(std::hypot(dx, dy), 1.0);
                const double travelled = m_particleFlight * along * along;
                out.x = static_cast<float>(sx + (dx / len) * travelled);
                out.y = static_cast<float>(sy + (dy / len) * travelled);
                out.a = static_cast<float>(a);
            }
        } else {
            const double burning = 1.0 - smoothstepd(p.life * 0.55, p.life, flying);
            const double a = burning * glint;
            const double swaying = p.sway * std::sin(p.swayRate * flying + p.phase) * std::min(flying / 0.25, 1.0);
            if (ring) {
                const double d = startRadius + ((radius - startRadius) * p.pace + p.drift * flying) * spread;
                const double dx = std::cos(p.heading);
                const double dy = std::sin(p.heading);
                out.x = static_cast<float>(ox + dx * d - dy * swaying);
                out.y = static_cast<float>(oy + dy * d + dx * swaying);
                out.a = static_cast<float>(a);
            } else {
                const double widening = 1.0 + FAN * moved * p.pace * spread;
                const double xx = ((p.column * length) * 0.5) * widening + swaying;
                const double hh = (startRadius + (radius - startRadius) * p.pace * spread) * (1.0 - BOW * p.column * p.column) + p.drift * flying * spread;
                out.x = static_cast<float>(ox + cs * xx + sn * hh);
                out.y = static_cast<float>(oy + sn * xx - cs * hh);
                out.a = static_cast<float>(a);
            }
        }
    }

    emit stateUpdated();
}
