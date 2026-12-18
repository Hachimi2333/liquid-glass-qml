// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)
// Exact optical, spring, glow, pull, cohesion, and timing constants preserved from upstream.

#pragma once

#include <array>

namespace LiquidGlass {

inline constexpr double DESIGN_HEIGHT = 120.0;
inline constexpr double SHADER_DPR_REF = 2.27;

struct SpringSpec {
    double omega;
    double zeta;
};

namespace Springs {
inline constexpr SpringSpec Press{16.0, 0.6};
inline constexpr SpringSpec HoverX{17.0, 0.42};
inline constexpr SpringSpec HoverY{12.0, 0.34};
inline constexpr SpringSpec DropletOut{5.0, 0.72};
inline constexpr SpringSpec DropletIn{13.0, 0.7};
inline constexpr SpringSpec BudBody{9.0, 0.6};
inline constexpr SpringSpec BudOut{10.8, 0.75};
inline constexpr SpringSpec BudIn{31.46, 1.0};
inline constexpr SpringSpec Slide{14.0, 0.75};
inline constexpr SpringSpec Drag{40.0, 0.999};
} // namespace Springs

namespace Layer {
inline constexpr double PressScale = 1.08;
inline constexpr double HoverScale = 1.04;
inline constexpr double HoverGrow = 0.08;
inline constexpr double MaxGrowPx = 6.0;
inline constexpr double DropletGap = 0.25;
inline constexpr double PulseDuration = 0.16;
inline constexpr double NodAt = 0.15;
inline constexpr double PulseKickX = 24.0;
inline constexpr double PulseKickY = 20.0;
inline constexpr double PulseBendAmount = 0.5;
inline constexpr double PulseBendIn = 30.0;
inline constexpr double PulseBendOut = 5.0;
inline constexpr double PulseBendEven = 4.0;
inline constexpr double PulseBendBack = 12.0;
} // namespace Layer

struct GlowSpec {
    double amount = 3.55;
    double stack = 3.0;
    double select = 0.45;
    double selectReach = 1.6;
    double selectSpread = 1.2;
    double selectLeave = 0.5;
    double reach = 1.65;
    double spread = 3.0;
    double hold = 0.2;
    double riseSpeed = 60.0;
    double fadeSpeed = 5.5;
    double spreadSpeed = 5.0;
    double cover = 0.9;
    double coverUntil = 0.1;
    double coverFadeSpeed = 10.0;
    double halo = 0.35;
};

inline constexpr GlowSpec GlowDefault{};
inline constexpr GlowSpec GlowSmall{
    3.55, 3.0, 0.45, 1.6, 1.2, 0.5,
    0.7, 0.7, 0.2, 24.0, 5.5, 5.0,
    0.9, 0.5, 10.0, 0.35
};
inline constexpr GlowSpec GlowMorph{
    3.55, 3.5, 0.45, 1.6, 1.2, 0.5,
    1.65, 3.0, 0.5, 60.0, 5.5, 5.0,
    0.9, 0.1, 10.0, 0.35
};
inline constexpr GlowSpec GlowMorphSmall{
    3.55, 3.5, 0.45, 1.6, 1.2, 0.5,
    0.7, 0.7, 0.5, 24.0, 5.5, 5.0,
    0.9, 0.5, 10.0, 0.35
};

namespace GlowBrief {
inline constexpr double Hold = 0.05;
inline constexpr double RiseSpeed = 90.0;
inline constexpr double FadeSpeed = 11.0;
inline constexpr double SpreadSpeed = 10.0;
} // namespace GlowBrief

namespace Mirror {
inline constexpr double Line = 1.0;
inline constexpr double Band = 0.7;
inline constexpr double Depth = 0.58;
inline constexpr double Fall = 1.0;
inline constexpr double Soft = 1.0;
inline constexpr double Gain = 1.8;
inline constexpr double Dim = 0.65;
inline constexpr double Under = 0.08;
inline constexpr double UnderFull = 0.24;
inline constexpr double Reach = 0.55;
inline constexpr double ReachMin = 24.0;
inline constexpr double ReachMax = 96.0;
inline constexpr double Near = 0.25;
inline constexpr double Mid = 0.35;
inline constexpr double Far = 0.4;
inline constexpr double Bounce = 0.6;
inline constexpr double Tint = 1.0;
} // namespace Mirror

namespace Light {
inline constexpr bool On = true;
inline constexpr double Strength = 0.3;
inline constexpr double StrengthDark = 0.16;
inline constexpr double Press = 1.0;
inline constexpr double Size = 0.9;
inline constexpr double SizeMin = 36.0;
inline constexpr double SizeMax = 180.0;
inline constexpr double Rise = 0.24;
inline constexpr double RiseBounce = 0.2;
inline constexpr double Fade = 0.42;
} // namespace Light

namespace Pull {
inline constexpr bool On = true;
inline constexpr double SmallUntil = 72.0;
inline constexpr double SmallReach = 4.0;
inline constexpr double SmallReachPerPx = 0.15;
inline constexpr double Reach = 3.0;
inline constexpr double ReachPerPx = 0.04;
inline constexpr double ReachMax = 10.0;
inline constexpr double Resistance = 0.55;
inline constexpr double Follow = 0.18;
inline constexpr double FollowPerPx = 5e-4;
inline constexpr double Release = 0.5;
inline constexpr double ReleaseBounce = 0.42;
inline constexpr double Stretch = 0.5;
inline constexpr double StretchPerSpeed = 7e-5;
inline constexpr double StretchPerDrift = 5e-5;
inline constexpr double SmallStretchMax = 0.2;
inline constexpr double StretchMax = 0.12;
inline constexpr double DriftIn = 12.0;
inline constexpr double DriftOut = 10.0;
} // namespace Pull

namespace Cohesion {
inline constexpr bool On = true;
inline constexpr double Reach = 1.2;
inline constexpr double ReachMin = 2.0;
inline constexpr double ReachMax = 6.0;
inline constexpr double LightShare = 0.07;
inline constexpr double LightFade = 1.0;
inline constexpr int MaxNeighbors = 4;

inline constexpr double softness(double height)
{
    if (!On) return 0.0;
    const double s = Reach * height;
    if (s < ReachMin) return ReachMin;
    if (s > ReachMax) return ReachMax;
    return s;
}
} // namespace Cohesion

namespace Bud {
inline constexpr double Wait = 0.117;
inline constexpr double Lead = 0.05;
inline constexpr double Stagger = 0.02;
inline constexpr double From = 0.5;
inline constexpr double Seed = 0.35;
inline constexpr double Grown = 0.55;
inline constexpr double GrownStep = 0.05;
inline constexpr double Overshoot = 0.06;
inline constexpr double Softness = 0.26;
} // namespace Bud

namespace Quick {
inline constexpr double StretchOpen = 2.12;
inline constexpr double StretchClose = 1.12;
inline constexpr double MorphOpen = 3.4;
inline constexpr double MorphClose = 2.08;
inline constexpr double MenuOpen = 0.4;
inline constexpr double MenuClose = 0.27;
inline constexpr double SwapMs = 250.0;
inline constexpr double DefaultSwapMs = 380.0;
} // namespace Quick

namespace ControlOptics {
inline constexpr double Refraction = 37.0;
inline constexpr double RestRefraction = 6.0;
inline constexpr double BevelWidth = 62.0;
inline constexpr double CornerRadius = 126.0;
inline constexpr double Magnification = 0.0;
inline constexpr double Dispersion = 0.12;
inline constexpr double BlurCenter = 0.35;
inline constexpr double BlurEdge = 2.2;
inline constexpr double FrostBlur = 4.0;
inline constexpr double RimIntensity = 0.55;
inline constexpr double TopReflection = 0.3;
inline constexpr double InnerShading = 0.1;
inline constexpr double CausticStrength = 0.08;
inline constexpr double ShadowOpacity = 0.12;
inline constexpr double ShadowSoftness = 34.0;
inline constexpr double ShadowOffset = 22.0;
} // namespace ControlOptics

namespace Gather {
inline constexpr double Span = 420.0;
inline constexpr double Reach = 1.15;
inline constexpr double InMs = 360.0;
inline constexpr double ReleaseMs = 220.0;
inline constexpr double RunMs = 1100.0;
inline constexpr double RampMs = 140.0;
inline constexpr double RingInMs = 120.0;
inline constexpr double Peek = 0.08;
inline constexpr double Tight = 28.0;
inline constexpr double Pull = 0.16;
inline constexpr double Falloff = 0.45;
inline constexpr double Haze = 16.0;
inline constexpr double Crest = 22.0;
inline constexpr double Trough = 8.0;
inline constexpr double Wake = 14.0;
inline constexpr double Split = 2.0;
} // namespace Gather

} // namespace LiquidGlass
