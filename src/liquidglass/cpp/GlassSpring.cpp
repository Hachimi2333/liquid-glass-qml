// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass (MIT — https://github.com/bilalgursen/liquid-glass)

#include "GlassSpring.h"

#include <algorithm>
#include <cmath>

namespace LiquidGlass {

bool stepSpring(GlassSpringState &s, double target, double omega, double zeta, double dt)
{
    if (dt <= 0.0) {
        return std::abs(s.x - target) >= 5e-4 * std::max(1.0, std::abs(target))
            || std::abs(s.v) >= 0.005 * std::max(1.0, std::abs(target));
    }

    const double d = s.x - target;
    if (zeta > 0.9995) {
        const double b = s.v + omega * d;
        const double e = std::exp(-omega * dt);
        s.x = target + (d + b * dt) * e;
        s.v = (s.v - omega * b * dt) * e;
    } else {
        const double wd = omega * std::sqrt(std::max(1e-8, 1.0 - zeta * zeta));
        const double b = (s.v + zeta * omega * d) / wd;
        const double e = std::exp(-zeta * omega * dt);
        const double cs = std::cos(wd * dt);
        const double sn = std::sin(wd * dt);
        const double x = (d * cs + b * sn) * e;
        s.x = target + x;
        s.v = e * wd * (b * cs - d * sn) - zeta * omega * x;
    }

    const double scale = std::max(1.0, std::abs(target));
    const bool settled = std::abs(s.x - target) < 5e-4 * scale && std::abs(s.v) < 0.005 * scale;
    if (settled) {
        s.x = target;
        s.v = 0.0;
    }
    return !settled;
}

double rubberBand(double offset, double limit, double resistance)
{
    if (!(limit > 0.0) || offset == 0.0) {
        return 0.0;
    }
    const double sign = offset > 0.0 ? 1.0 : -1.0;
    return sign * limit * (1.0 - 1.0 / ((std::abs(offset) * resistance) / limit + 1.0));
}

double clampd(double v, double a, double b)
{
    return std::clamp(v, a, b);
}

double smoothstepd(double a, double b, double v)
{
    if (b == a) {
        return v >= b ? 1.0 : 0.0;
    }
    const double t = clampd((v - a) / (b - a), 0.0, 1.0);
    return t * t * (3.0 - 2.0 * t);
}

double lerpd(double a, double b, double t)
{
    return a + (b - a) * t;
}

double bezierSolve(double x1, double y1, double x2, double y2, double x)
{
    if (x <= 0.0) return 0.0;
    if (x >= 1.0) return 1.0;
    auto eval = [](double s, double a, double c) {
        const double r = 1.0 - s;
        return 3.0 * r * r * s * a + 3.0 * r * s * s * c + s * s * s;
    };
    double lo = 0.0;
    double hi = 1.0;
    for (int i = 0; i < 24; ++i) {
        const double s = 0.5 * (lo + hi);
        if (eval(s, x1, x2) < x) {
            lo = s;
        } else {
            hi = s;
        }
    }
    return eval(0.5 * (lo + hi), y1, y2);
}

} // namespace LiquidGlass
