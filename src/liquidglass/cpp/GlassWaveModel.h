// Copyright (c) 2026 Hachimi2333 — MIT License
// Distortion Waves model ported verbatim from bilalgursen/liquid-glass (glass-wave-model.ts),
// itself ported from Jakub Antalik's Distortion Waves 0.1.0 (MIT — https://github.com/Jakubantalik/Libraries.dev)

#pragma once

#include <QColor>
#include <QObject>
#include <QQmlEngine>
#include <QRectF>
#include <QVector3D>
#include <QVector4D>
#include <vector>

class GlassWaveModel : public QObject {
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(QString from READ from WRITE setFrom NOTIFY configChanged)
    Q_PROPERTY(QString paletteName READ paletteName WRITE setPaletteName NOTIFY configChanged)
    Q_PROPERTY(QVariantList customColors READ customColors WRITE setCustomColors NOTIFY configChanged)
    Q_PROPERTY(bool lightSurface READ lightSurface WRITE setLightSurface NOTIFY configChanged)
    Q_PROPERTY(double width READ width WRITE setWidth NOTIFY sizeChanged)
    Q_PROPERTY(double height READ height WRITE setHeight NOTIFY sizeChanged)
    Q_PROPERTY(QRectF sourceRect READ sourceRect WRITE setSourceRect NOTIFY configChanged)
    Q_PROPERTY(double progress READ progress WRITE setProgress NOTIFY progressChanged)
    Q_PROPERTY(double durationSeconds READ durationSeconds NOTIFY configChanged)

    // Uniforms exposed to glass_wave_main.frag (packed into std140-safe vec4s)
    Q_PROPERTY(QVector4D uF0 READ uF0 NOTIFY stateUpdated)
    Q_PROPERTY(QVector4D uF1 READ uF1 NOTIFY stateUpdated)
    Q_PROPERTY(QVector4D uF2 READ uF2 NOTIFY stateUpdated)
    Q_PROPERTY(QVector4D uF3 READ uF3 NOTIFY stateUpdated)
    Q_PROPERTY(QVector4D uF4 READ uF4 NOTIFY stateUpdated)

    Q_PROPERTY(QVector3D uPal0 READ uPal0 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal1 READ uPal1 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal2 READ uPal2 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal3 READ uPal3 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal4 READ uPal4 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal5 READ uPal5 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal6 READ uPal6 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal7 READ uPal7 NOTIFY configChanged)
    Q_PROPERTY(QVector3D uPal8 READ uPal8 NOTIFY configChanged)
    Q_PROPERTY(float uPalCount READ uPalCount NOTIFY configChanged)
    Q_PROPERTY(QVector3D uAhead READ uAhead NOTIFY configChanged)
    Q_PROPERTY(QVector3D uBehind READ uBehind NOTIFY configChanged)

    Q_PROPERTY(QVector3D uLump0 READ uLump0 NOTIFY stateUpdated)
    Q_PROPERTY(QVector3D uLump1 READ uLump1 NOTIFY stateUpdated)
    Q_PROPERTY(QVector3D uLump2 READ uLump2 NOTIFY stateUpdated)
    Q_PROPERTY(QVector3D uLump3 READ uLump3 NOTIFY stateUpdated)
    Q_PROPERTY(QVector3D uLump4 READ uLump4 NOTIFY stateUpdated)
    Q_PROPERTY(QVector3D uLump5 READ uLump5 NOTIFY stateUpdated)
    Q_PROPERTY(QVector3D uLump6 READ uLump6 NOTIFY stateUpdated)

    // Style uniforms
    Q_PROPERTY(float uAmplitude READ uAmplitude NOTIFY configChanged)
    Q_PROPERTY(float uLensWidth READ uLensWidth NOTIFY configChanged)
    Q_PROPERTY(float uAberration READ uAberration NOTIFY configChanged)
    Q_PROPERTY(float uBlur READ uBlur NOTIFY configChanged)
    Q_PROPERTY(float uBlurAhead READ uBlurAhead NOTIFY configChanged)
    Q_PROPERTY(float uBlurBehind READ uBlurBehind NOTIFY configChanged)
    Q_PROPERTY(float uLead READ uLead NOTIFY configChanged)
    Q_PROPERTY(float uTail READ uTail NOTIFY configChanged)
    Q_PROPERTY(float uStrength READ uStrength NOTIFY configChanged)
    Q_PROPERTY(float uRimWidth READ uRimWidth NOTIFY configChanged)
    Q_PROPERTY(float uRimSoftness READ uRimSoftness NOTIFY configChanged)
    Q_PROPERTY(float uCorner READ uCorner NOTIFY configChanged)
    Q_PROPERTY(float uUneven READ uUneven NOTIFY configChanged)
    Q_PROPERTY(float uPulse READ uPulse NOTIFY configChanged)
    Q_PROPERTY(float uHairW READ uHairW NOTIFY configChanged)
    Q_PROPERTY(float uHairO READ uHairO NOTIFY configChanged)
    Q_PROPERTY(float uHairWhite READ uHairWhite NOTIFY configChanged)

public:
    struct ParticleSpot {
        float x = 0.0f;
        float y = 0.0f;
        float a = 0.0f;
        float size = 1.8f;
    };

    explicit GlassWaveModel(QObject *parent = nullptr);

    QString from() const { return m_from; }
    void setFrom(const QString &f);

    QString paletteName() const { return m_paletteName; }
    void setPaletteName(const QString &p);

    QVariantList customColors() const { return m_customColors; }
    void setCustomColors(const QVariantList &colors);

    bool lightSurface() const { return m_lightSurface; }
    void setLightSurface(bool l);

    double width() const { return m_width; }
    void setWidth(double w);

    double height() const { return m_height; }
    void setHeight(double h);

    QRectF sourceRect() const { return m_sourceRect; }
    void setSourceRect(const QRectF &r);

    double progress() const { return m_progress; }
    void setProgress(double p);

    double durationSeconds() const { return m_duration; }

    QVector4D uF0() const { return m_uF[0]; }
    QVector4D uF1() const { return m_uF[1]; }
    QVector4D uF2() const { return m_uF[2]; }
    QVector4D uF3() const { return m_uF[3]; }
    QVector4D uF4() const { return m_uF[4]; }

    QVector3D uPal0() const { return m_uPal[0]; }
    QVector3D uPal1() const { return m_uPal[1]; }
    QVector3D uPal2() const { return m_uPal[2]; }
    QVector3D uPal3() const { return m_uPal[3]; }
    QVector3D uPal4() const { return m_uPal[4]; }
    QVector3D uPal5() const { return m_uPal[5]; }
    QVector3D uPal6() const { return m_uPal[6]; }
    QVector3D uPal7() const { return m_uPal[7]; }
    QVector3D uPal8() const { return m_uPal[8]; }
    float uPalCount() const { return m_uPalCount; }
    QVector3D uAhead() const { return m_uAhead; }
    QVector3D uBehind() const { return m_uBehind; }

    QVector3D uLump0() const { return m_uLumps[0]; }
    QVector3D uLump1() const { return m_uLumps[1]; }
    QVector3D uLump2() const { return m_uLumps[2]; }
    QVector3D uLump3() const { return m_uLumps[3]; }
    QVector3D uLump4() const { return m_uLumps[4]; }
    QVector3D uLump5() const { return m_uLumps[5]; }
    QVector3D uLump6() const { return m_uLumps[6]; }

    float uAmplitude() const { return m_uAmplitude; }
    float uLensWidth() const { return m_uLensWidth; }
    float uAberration() const { return m_uAberration; }
    float uBlur() const { return m_uBlur; }
    float uBlurAhead() const { return m_uBlurAhead; }
    float uBlurBehind() const { return m_uBlurBehind; }
    float uLead() const { return m_uLead; }
    float uTail() const { return m_uTail; }
    float uStrength() const { return m_uStrength; }
    float uRimWidth() const { return m_uRimWidth; }
    float uRimSoftness() const { return m_uRimSoftness; }
    float uCorner() const { return m_uCorner; }
    float uUneven() const { return m_uUneven; }
    float uPulse() const { return m_uPulse; }
    float uHairW() const { return m_uHairW; }
    float uHairO() const { return m_uHairO; }
    float uHairWhite() const { return m_uHairWhite; }

    const std::vector<ParticleSpot> &particleSpots() const { return m_spots; }

signals:
    void configChanged();
    void sizeChanged();
    void progressChanged();
    void stateUpdated();

private:
    struct ParticleDef {
        int index = 0;
        double column = 0.0;
        double heading = 0.0;
        double pace = 0.0;
        double drift = 0.0;
        double sway = 0.0;
        double swayRate = 0.0;
        double twinkleRate = 0.0;
        double phase = 0.0;
        double life = 0.0;
        double size = 0.0;
        double brightness = 0.0;
        double hop = 0.0;
        double hopOffset = 0.0;
    };

    void rebuildStyle();
    void evaluate();

    QString m_from = QStringLiteral("top");
    QString m_paletteName = QStringLiteral("colorful");
    QVariantList m_customColors;
    bool m_lightSurface = false;
    double m_width = 1200.0;
    double m_height = 800.0;
    QRectF m_sourceRect;
    double m_progress = 0.0;
    double m_duration = 2.68;

    // Effective style parameters
    int m_type = 0; // 0=vertical, 1=horizontal, 2=center
    double m_anticipation = 0.5;
    double m_travel = 2.28;
    double m_launchGap = 0.0;
    double m_linger = -0.35;
    double m_rimFade = 3.03;
    double m_pull = 24.0;
    double m_inhale = 56.0;
    double m_gatherGlow = 0.33;
    double m_gatherDots = 1.0;
    double m_swell = 22.0;
    double m_hairlineLinger = 0.47;
    double m_hairlineFade = 3.0;
    double m_orientation = 0.5;
    int m_particleCount = 64;
    double m_particleSize = 1.8;
    double m_particleReach = 150.0;
    double m_particleFlight = 30.0;
    double m_particleGap = 24.0;
    double m_particleLife = 2.19;
    double m_particleSpread = 1.0;

    float m_uAmplitude = 34.0f;
    float m_uLensWidth = 150.0f;
    float m_uAberration = 0.78f;
    float m_uBlur = 18.0f;
    float m_uBlurAhead = 90.0f;
    float m_uBlurBehind = 240.0f;
    float m_uLead = 130.0f;
    float m_uTail = 300.0f;
    float m_uStrength = 0.92f;
    float m_uRimWidth = 14.0f;
    float m_uRimSoftness = 343.0f;
    float m_uCorner = 62.0f;
    float m_uUneven = 1.0f;
    float m_uPulse = 0.6f;
    float m_uHairW = 1.5f;
    float m_uHairO = 0.9f;
    float m_uHairWhite = 0.95f;

    std::array<QVector4D, 5> m_uF{};
    std::array<QVector3D, 9> m_uPal{};
    float m_uPalCount = 7.0f;
    QVector3D m_uAhead{};
    QVector3D m_uBehind{};
    std::array<QVector3D, 7> m_uLumps{};

    std::vector<ParticleDef> m_particles;
    std::vector<ParticleSpot> m_spots;
};
