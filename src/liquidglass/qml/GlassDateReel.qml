// Copyright (c) 2026 Hachimi2333 — MIT License
// Ported from bilalgursen/liquid-glass glass-date-reel.tsx (MIT — https://github.com/bilalgursen/liquid-glass)
// Geometry & physics measured from Arc UI Date Reel (row=36, angle=20°, radius=3.36r, depth=4r, fade=1.5).

pragma ComponentBehavior: Bound
import QtQuick
import LiquidGlass

Item {
    id: reelRoot

    property string mode: "datetime" // "datetime" | "date" | "time"
    property int hourCycle: 12       // 12 | 24
    property int minuteStep: 1       // 1 | 5 | 10 | 15 | 30
    property int minYear: 2020
    property int maxYear: 2035
    property bool intro: true

    property int year: 2026
    property int month: 12 // 1..12
    property int day: 18   // 1..31
    property int hour: 9   // 0..23
    property int minute: 0 // 0..59

    readonly property string isoValue: {
        function p2(n) { return (n < 10 ? "0" : "") + n }
        var dStr = year + "-" + p2(month) + "-" + p2(day)
        var tStr = p2(hour) + ":" + p2(minute)
        if (mode === "date") return dStr
        if (mode === "time") return tStr
        return dStr + "T" + tStr
    }

    signal valueChangedByUser(string newIso)

    readonly property real rowHeight: 36.0
    readonly property real rowAngle: 20.0 * Math.PI / 180.0
    readonly property real drumRadius: 3.36
    readonly property real eyeDepth: 4.0
    readonly property int sideRows: 4
    readonly property int wheelHeight: rowHeight * 5

    property var monthNames: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

    function daysInMonth(y, m) {
        return new Date(y, m, 0).getDate()
    }

    function buildWheels() {
        var list = []
        if (mode === "datetime" || mode === "date") {
            list.push({
                id: "month", width: 64, min: 1, count: 12, step: 1, cyclic: true,
                currentIdx: month - 1,
                formatter: function(idx) { return reelRoot.monthNames[((idx % 12) + 12) % 12] }
            })
            const maxD = daysInMonth(year, month)
            list.push({
                id: "day", width: 48, min: 1, count: maxD, step: 1, cyclic: true,
                currentIdx: Math.min(day, maxD) - 1,
                formatter: function(idx) {
                    var v = 1 + (((idx % maxD) + maxD) % maxD)
                    return String(v)
                }
            })
            const yCount = Math.max(1, maxYear - minYear + 1)
            list.push({
                id: "year", width: 68, min: minYear, count: yCount, step: 1, cyclic: false,
                currentIdx: Math.max(0, Math.min(yCount - 1, year - minYear)),
                formatter: function(idx) {
                    var c = Math.max(0, Math.min(yCount - 1, idx))
                    return String(minYear + c)
                }
            })
        }
        if (mode === "datetime" || mode === "time") {
            if (hourCycle === 12) {
                const h12 = hour % 12 || 12
                list.push({
                    id: "hour", width: 48, min: 1, count: 12, step: 1, cyclic: true,
                    currentIdx: h12 - 1,
                    formatter: function(idx) { return String(1 + (((idx % 12) + 12) % 12)) }
                })
            } else {
                list.push({
                    id: "hour", width: 48, min: 0, count: 24, step: 1, cyclic: true,
                    currentIdx: hour,
                    formatter: function(idx) {
                        var v = ((idx % 24) + 24) % 24
                        return (v < 10 ? "0" : "") + v
                    }
                })
            }
            const mStep = Math.max(1, Math.min(60, minuteStep))
            const mCount = Math.ceil(60 / mStep)
            list.push({
                id: "minute", width: 48, min: 0, count: mCount, step: mStep, cyclic: true,
                currentIdx: Math.floor(minute / mStep),
                formatter: function(idx) {
                    var v = (((idx % mCount) + mCount) % mCount) * mStep
                    return (v < 10 ? "0" : "") + v
                }
            })
            if (hourCycle === 12) {
                list.push({
                    id: "period", width: 52, min: 0, count: 2, step: 1, cyclic: false,
                    currentIdx: hour >= 12 ? 1 : 0,
                    formatter: function(idx) { return idx === 0 ? "AM" : "PM" }
                })
            }
        }
        return list
    }

    function commitWheel(wheelId, idx) {
        var before = isoValue
        if (wheelId === "month") {
            month = 1 + (((idx % 12) + 12) % 12)
            day = Math.min(day, daysInMonth(year, month))
        } else if (wheelId === "day") {
            const md = daysInMonth(year, month)
            day = 1 + (((idx % md) + md) % md)
        } else if (wheelId === "year") {
            year = Math.max(minYear, Math.min(maxYear, minYear + idx))
            day = Math.min(day, daysInMonth(year, month))
        } else if (wheelId === "hour") {
            if (hourCycle === 12) {
                const h12 = 1 + (((idx % 12) + 12) % 12)
                const isPm = hour >= 12
                hour = (h12 % 12) + (isPm ? 12 : 0)
            } else {
                hour = ((idx % 24) + 24) % 24
            }
        } else if (wheelId === "minute") {
            const mStep = Math.max(1, Math.min(60, minuteStep))
            const mCount = Math.ceil(60 / mStep)
            minute = (((idx % mCount) + mCount) % mCount) * mStep
        } else if (wheelId === "period") {
            const wasPm = hour >= 12
            const wantPm = idx > 0
            if (wasPm !== wantPm) {
                hour = wantPm ? ((hour % 12) + 12) : (hour % 12)
            }
        }
        if (before !== isoValue) valueChangedByUser(isoValue)
    }

    readonly property var wheelSpecs: buildWheels()

    implicitWidth: wheelsRow.implicitWidth + 24
    implicitHeight: wheelHeight
    opacity: enabled ? 1.0 : 0.45

    // Flat quiet selection band across every wheel
    Rectangle {
        id: centerBand
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.right: parent.right
        height: reelRoot.rowHeight
        radius: 10
        color: GlassTheme.darkMode ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0, 0, 0, 0.055)
    }

    Row {
        id: wheelsRow
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            // Retain the other drums and their focus when a date changes.
            model: reelRoot.wheelSpecs.length
            delegate: Item {
                id: reelColumn
                required property int index
                readonly property var modelData: reelRoot.wheelSpecs[index]
                activeFocusOnTab: true
                Accessible.role: Accessible.SpinBox
                Accessible.name: modelData.id
                Accessible.description: modelData.formatter(modelData.currentIdx)
                Accessible.onIncreaseAction: moveBy(1)
                Accessible.onDecreaseAction: moveBy(-1)
                Keys.onUpPressed: moveBy(-1)
                Keys.onDownPressed: moveBy(1)

                width: modelData.width
                height: reelRoot.wheelHeight
                clip: true

                property real pos: modelData.currentIdx
                property real targetIdx: modelData.currentIdx
                property string motion: "rest" // "rest" | "drag" | "glide" | "spring"
                property real velocity: 0.0
                property real glideRate: 0.0
                property real springVel: 0.0
                property bool introRunning: false

                Component.onCompleted: {
                    if (reelRoot.intro && !GlassTheme.reducedMotion) {
                        introRunning = true
                        pos = modelData.currentIdx - (6 + index)
                        introWait.interval = index * 70 + 40
                        introWait.start()
                    }
                }

                Timer {
                    id: introWait
                    repeat: false
                    onTriggered: {
                        reelColumn.motion = "spring"
                    }
                }

                onModelDataChanged: {
                    if (motion === "rest" && !introRunning && modelData) {
                        pos = modelData.currentIdx
                        targetIdx = modelData.currentIdx
                    }
                }

                function moveBy(delta) {
                    introWait.stop()
                    introRunning = false
                    targetIdx = clampTarget(Math.round(targetIdx) + delta)
                    springVel = 0
                    if (GlassTheme.reducedMotion) settle()
                    else motion = "spring"
                }

                function settle() {
                    targetIdx = clampTarget(Math.round(targetIdx))
                    pos = targetIdx
                    springVel = 0
                    motion = "rest"
                    if (!introRunning) reelRoot.commitWheel(modelData.id, targetIdx)
                    introRunning = false
                    pos = targetIdx = modelData.currentIdx
                }

                function clampTarget(idx) {
                    if (modelData.cyclic) return idx
                    return Math.max(0, Math.min(modelData.count - 1, idx))
                }

                function rubberPos(raw) {
                    if (modelData.cyclic) return raw
                    if (raw < 0) {
                        const lim = 3.0
                        return -lim * (1.0 - 1.0 / ((-raw * 0.5) / lim + 1.0))
                    }
                    var maxI = modelData.count - 1
                    if (raw > maxI) {
                        const over = raw - maxI
                        const lim2 = 3.0
                        return maxI + lim2 * (1.0 - 1.0 / ((over * 0.5) / lim2 + 1.0))
                    }
                    return raw
                }

                FrameAnimation {
                    running: reelColumn.visible && (reelColumn.motion === "spring" || reelColumn.motion === "glide")
                    onTriggered: {
                        var dt = Math.min(frameTime, 1.0 / 30.0)
                        if (GlassTheme.reducedMotion) {
                            reelColumn.settle()
                            return
                        }
                        if (reelColumn.motion === "glide") {
                            const step = reelColumn.velocity * dt
                            reelColumn.pos += step
                            reelColumn.velocity *= Math.exp(-3.0 * dt)
                            if (!reelColumn.modelData.cyclic && (reelColumn.pos < -0.5 || reelColumn.pos > reelColumn.modelData.count - 0.5)) {
                                reelColumn.targetIdx = reelColumn.clampTarget(Math.round(reelColumn.pos))
                                reelColumn.motion = "spring"
                                reelColumn.springVel = reelColumn.velocity
                            } else if (Math.abs(reelColumn.velocity) < 1.2) {
                                reelColumn.targetIdx = reelColumn.clampTarget(Math.round(reelColumn.pos))
                                reelColumn.motion = "spring"
                                reelColumn.springVel = reelColumn.velocity
                            }
                        } else if (reelColumn.motion === "spring") {
                            // Critically damped settle (omega=17.5, zeta=1.04)
                            const omega = 17.5
                            const zeta = 1.04
                            const d = reelColumn.pos - reelColumn.targetIdx
                            const acc = -omega * omega * d - 2.0 * zeta * omega * reelColumn.springVel
                            reelColumn.springVel += acc * dt
                            reelColumn.pos += reelColumn.springVel * dt
                            if (Math.abs(reelColumn.pos - reelColumn.targetIdx) < 0.002 && Math.abs(reelColumn.springVel) < 0.02) {
                                reelColumn.settle()
                            }
                        }
                    }
                }

                // Drum rows
                Repeater {
                    model: reelRoot.sideRows * 2 + 1
                    delegate: Item {
                        id: drumRow
                        required property int index
                        readonly property int rel: index - reelRoot.sideRows
                        readonly property real baseIdx: Math.round(reelColumn.pos) + rel
                        readonly property real offset: baseIdx - reelColumn.pos
                        readonly property real ang: offset * reelRoot.rowAngle
                        readonly property bool hiddenByRange: !reelColumn.modelData.cyclic && (baseIdx < 0 || baseIdx >= reelColumn.modelData.count)
                        readonly property real persp: reelRoot.eyeDepth / (reelRoot.eyeDepth + 1.0 - Math.cos(ang))
                        readonly property bool inBand: Math.abs(offset) < 0.45

                        width: reelColumn.width
                        height: reelRoot.rowHeight
                        y: (reelColumn.height - height) * 0.5 + Math.sin(ang) * reelRoot.drumRadius * reelRoot.rowHeight * persp
                        scale: persp * (0.85 + 0.15 * Math.cos(ang))
                        opacity: hiddenByRange ? 0.0 : Math.pow(Math.max(0.0, Math.cos(ang)), 1.5)
                        visible: !hiddenByRange && Math.abs(ang) < Math.PI * 0.49

                        Text {
                            anchors.centerIn: parent
                            text: reelColumn.modelData.formatter(Math.round(drumRow.baseIdx))
                            color: drumRow.inBand ? GlassTheme.textColor : GlassTheme.textMutedColor
                            font.pixelSize: 16
                            font.weight: drumRow.inBand ? Font.DemiBold : Font.Medium
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    preventStealing: true
                    enabled: reelRoot.enabled
                    cursorShape: Qt.PointingHandCursor
                    property real startY: 0
                    property real startPos: 0
                    property real lastY: 0
                    property real lastT: 0
                    property real velRows: 0
                    property bool moved: false

                    onPressed: function(mouse) {
                        reelColumn.forceActiveFocus(Qt.MouseFocusReason)
                        introWait.stop()
                        reelColumn.introRunning = false
                        startY = mouse.y
                        startPos = reelColumn.pos
                        lastY = mouse.y
                        lastT = Date.now()
                        velRows = 0
                        moved = false
                        reelColumn.motion = "drag"
                    }
                    onPositionChanged: function(mouse) {
                        if (!pressed) return
                        var dy = mouse.y - startY
                        if (!moved && Math.abs(dy) < 3) return
                        moved = true
                        var now = Date.now()
                        var dtSec = Math.max(0.001, (now - lastT) / 1000.0)
                        velRows = ((lastY - mouse.y) / 42.0) / dtSec
                        lastY = mouse.y
                        lastT = now
                        reelColumn.pos = reelColumn.rubberPos(startPos + (startY - mouse.y) / 42.0)
                    }
                    onReleased: function(mouse) {
                        if (!moved) {
                            // Tap above or below center steps by 1
                            const delta = mouse.y < reelColumn.height * 0.38 ? -1 : (mouse.y > reelColumn.height * 0.62 ? 1 : 0)
                            reelColumn.targetIdx = reelColumn.clampTarget(Math.round(reelColumn.pos) + delta)
                            reelColumn.motion = "spring"
                        } else if (!GlassTheme.reducedMotion && Date.now() - lastT <= 80 && Math.abs(velRows) > 2.2) {
                            reelColumn.velocity = Math.max(-35, Math.min(35, velRows))
                            reelColumn.motion = "glide"
                        } else {
                            reelColumn.targetIdx = reelColumn.clampTarget(Math.round(reelColumn.pos))
                            reelColumn.motion = "spring"
                        }
                    }
                    onCanceled: {
                        reelColumn.pos = reelColumn.targetIdx = reelColumn.modelData.currentIdx
                        reelColumn.motion = "rest"
                    }
                    onWheel: function(we) {
                        var delta = we.angleDelta.y > 0 ? -1 : 1
                        reelColumn.moveBy(delta)
                        we.accepted = true
                    }
                }
            }
        }
    }
}
