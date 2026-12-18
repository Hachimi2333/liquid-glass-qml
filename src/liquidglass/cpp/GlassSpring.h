// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#pragma once

#include "GlassConstants.h"

namespace LiquidGlass {

struct GlassSpringState {
    double x = 0.0;
    double v = 0.0;
};

bool stepSpring(GlassSpringState &s, double target, double omega, double zeta, double dt);

inline bool stepSpring(GlassSpringState &s, double target, SpringSpec spec, double dt)
{
    return stepSpring(s, target, spec.omega, spec.zeta, dt);
}

double rubberBand(double offset, double limit, double resistance = 0.55);
double clampd(double v, double a = 0.0, double b = 1.0);
double smoothstepd(double a, double b, double v);
double lerpd(double a, double b, double t);
double bezierSolve(double x1, double y1, double x2, double y2, double x);

} // namespace LiquidGlass
