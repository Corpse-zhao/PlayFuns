// Copyright (c) 2026 PlayFuns
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).

import Foundation

// @ninebot-theme
// id: pulsetunnel
// swiftCase: pulseTunnel
// kotlinCase: PULSE_TUNNEL
// tier: community
// order: 1200
// name: 脉冲隧道
// shortTag: 全屏流动光环
// subtitle: 持续外扩光环 · 旋转光栅 · 速度驱动强度
// description: 深空底上的同心光环以恒定节奏向外扩散并淡出，配合缓慢旋转的放射光栅与横向扫描线形成持续流动感；车速越高光环越亮、外扩越快，中部显示整瓦功率或纵向 G，底部无框排布时间、电压与单次里程。
// author: @playfuns
// authorUrl: https://github.com/Corpse-zhao
// appearance: dark
// brands: all
// screens: all
// tags: scifi, minimal
// entry: drawPulseTunnelTheme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true

// MARK: - Palette

private let pulseBgDeep = rgba(4.0, 7.0, 16.0)
private let pulseBgEdge = rgba(10.0, 18.0, 38.0)
private let pulseCyan = rgba(64.0, 224.0, 255.0)
private let pulseViolet = rgba(150.0, 120.0, 255.0)
private let pulseAmber = rgba(255.0, 186.0, 96.0)
private let pulseRegen = rgba(76.0, 231.0, 157.0)

private func pulsePalette() -> DashThemePalette {
    return DashThemePalette(
        isDark: true,
        bgPrimary: pulseBgDeep,
        surfaceFill: rgba(14.0, 24.0, 46.0),
        surfaceStroke: rgba(64.0, 224.0, 255.0, 0.32),
        trackFill: rgba(120.0, 148.0, 186.0, 0.20),
        textPrimary: rgba(248.0, 252.0, 255.0),
        textSecondary: rgba(188.0, 206.0, 230.0),
        textMuted: rgba(126.0, 144.0, 172.0),
        accentPrimary: pulseCyan,
        accentSecondary: pulseViolet,
        accentWarn: pulseAmber,
        accentDanger: rgba(248.0, 88.0, 92.0),
        accentRegen: pulseRegen
    )
}

// MARK: - Full-screen dynamic field

/// 同心光环：半径随相位持续外扩，接近边缘时淡出。
/// 全部绘制在 clipOutKeepouts 之前，按 Spec 允许扩散至整屏。
private func pulseRings(canvas: DashCanvas, cx: Double, cy: Double,
                        maxR: Double, phase: Double, energy: Double) {
    let count = 16
    let travel = 0.62 + energy * 0.95
    for i in 0..<count {
        let base = toDouble(i) / toDouble(count)
        let progress = dRem(base + phase * travel, 1.0)
        let radius = progress * maxR
        if radius >= 6.0 {
            // 越靠外越淡，形成隧道纵深
            let fade = (1.0 - progress) * (1.0 - progress)
            let alpha = dClamp(0.10 + fade * (0.34 + energy * 0.42), 0.0, 0.86)
            let color = mixColor(pulseCyan, pulseViolet, progress)
            canvas.drawArc(
                cx: cx, cy: cy, radius: radius,
                startDeg: 0.0, endDeg: 360.0,
                color: withAlpha(color, alpha),
                lineWidth: dMax(1.0, 3.4 * fade + energy * 1.6),
                cap: DashLineCap.round
            )
        }
    }
}

/// 放射光栅：整体缓慢旋转，每根长度用正弦错相，形成"呼吸"的星芒。
private func pulseRays(canvas: DashCanvas, cx: Double, cy: Double,
                       maxR: Double, phase: Double, energy: Double) {
    let count = 40
    let rotation = phase * 2.0 * DASH_PI * 0.35
    for i in 0..<count {
        let angle = rotation + toDouble(i) * 2.0 * DASH_PI / toDouble(count)
        let wobble = dSin(phase * 2.0 * DASH_PI * 1.7 + toDouble(i) * 0.42)
        let reach = maxR * (0.30 + 0.42 * (0.5 + 0.5 * wobble) + energy * 0.24)
        let x1 = cx + dCos(angle) * maxR * 0.10
        let y1 = cy + dSin(angle) * maxR * 0.10
        let x2 = cx + dCos(angle) * reach
        let y2 = cy + dSin(angle) * reach
        let alpha = 0.05 + 0.16 * (0.5 + 0.5 * wobble) + energy * 0.10
        canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2,
                        color: withAlpha(pulseViolet, alpha),
                        width: 1.0, cap: DashLineCap.round)
    }
}

/// 横向扫描线：上下往复，给静态画面一个明确的运动参照。
private func pulseScanline(canvas: DashCanvas, sp: DashScreenProfile, phase: Double, energy: Double) {
    let sweep = 0.5 + 0.5 * dSin(phase * 2.0 * DASH_PI)
    let y = sweep * sp.height
    let h = 26.0 + energy * 18.0
    var colors: [DashColor] = []
    colors.append(rgba(64.0, 224.0, 255.0, 0.0))
    colors.append(rgba(64.0, 224.0, 255.0, 0.055 + energy * 0.05))
    colors.append(rgba(64.0, 224.0, 255.0, 0.0))
    var stops: [Double] = []
    stops.append(0.0)
    stops.append(0.5)
    stops.append(1.0)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: y - h * 0.5, width: sp.width, height: h),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: 1.0,
        colors: colors, locations: stops
    )
}

// MARK: - Entry

public func drawPulseTunnelTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "pulsetunnel",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let pal = pulsePalette()
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen
    let wr = stage.workRect
    let phase = ctx.fx.ambientPhase

    // 强度：车速与输出功率共同驱动，静止时仍保留基础流动
    let speedEnergy = dClamp(ctx.fx.speedFrac, 0.0, 1.0)
    let powerEnergy = dClamp(ctx.fx.loadOutFrac, 0.0, 1.0)
    let energy = dClamp(speedEnergy * 0.72 + powerEnergy * 0.55, 0.0, 1.0)

    // 1. 整屏底色（径向：中心亮、边缘沉）
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
                    color: pal.bgPrimary)

    let heroH = stage.upperHeroSlot.rect.height
    let cx = wr.midX
    let cy = wr.minY + heroH * 0.54
    let maxR = dMax(sp.width, sp.height) * 0.86

    canvas.drawRadialGlow(
        cx: cx, cy: cy,
        radius: maxR * (0.78 + energy * 0.22),
        innerColor: withAlpha(pulseBgEdge, 0.92),
        outerColor: withAlpha(pal.bgPrimary, 1.0)
    )

    // 2. 全屏动态层（故意忽略原车遮挡区，让动效铺满）
    pulseRays(canvas: canvas, cx: cx, cy: cy, maxR: maxR, phase: phase, energy: energy)
    pulseRings(canvas: canvas, cx: cx, cy: cy, maxR: maxR, phase: phase, energy: energy)
    pulseScanline(canvas: canvas, sp: sp, phase: phase, energy: energy)

    // 3. 中心光晕随功率增亮
    canvas.drawRadialGlow(
        cx: cx, cy: cy,
        radius: mPx(m, 150.0) * (1.0 + energy * 0.30),
        innerColor: withAlpha(pulseCyan, 0.10 + energy * 0.16),
        outerColor: withAlpha(pulseCyan, 0.0)
    )

    // 4. 读数层：裁剪掉原车遮挡区
    canvas.save()
    canvas.clipOutKeepouts()

    // 车速可用宽度（避开右侧悬浮卡片与导航视口）
    var halfClear = dMin(cx - wr.minX, wr.maxX - cx) - mWx(m, 14.0)
    if let fk = sp.floatingKeepout {
        if fk.minX > cx {
            halfClear = dMin(halfClear, fk.minX - cx - mWx(m, 12.0))
        } else if fk.maxX < cx {
            halfClear = dMin(halfClear, cx - fk.maxX - mWx(m, 12.0))
        }
    }
    if stage.navSlot.isVisible {
        let nr = stage.navSlot.rect
        if nr.maxX < cx {
            halfClear = dMin(halfClear, cx - nr.maxX - mWx(m, 12.0))
        } else if nr.minX > cx {
            halfClear = dMin(halfClear, nr.minX - cx - mWx(m, 12.0))
        }
    }

    let glow = rgba(0.0, 0.0, 0.0, 0.82)
    let started = s.speedKmh >= 0.6
    if started {
        let speedText = "\(iMax(0, roundInt(s.speedKmh)))"
        let basePoint = strLen(speedText) >= 3 ? 116.0 : 134.0
        let fitPoint = dMax(mSp(m, 62.0),
                            (halfClear * 2.0) / (toDouble(iMax(2, strLen(speedText))) * 0.62))
        let speedPoint = dMin(mSp(m, basePoint), fitPoint)
        let speedColor = mixColor(pal.textPrimary, pulseCyan, energy * 0.55)
        var gradientColors: [DashColor] = []
        gradientColors.append(speedColor)
        gradientColors.append(withAlpha(pal.textPrimary, 0.92))
        canvas.drawGradientText(
            text: speedText,
            x: cx, y: cy - mHy(m, 4.0),
            size: speedPoint,
            colors: gradientColors,
            glowColor: glow,
            align: DashTextAlign.center
        )
        canvas.drawText(
            text: "km/h", x: cx, y: cy + mHy(m, 44.0),
            size: mSp(m, 16.5), weight: DashFontWeight.bold,
            color: withAlpha(pal.textSecondary, 0.90),
            align: DashTextAlign.center
        )
    } else {
        canvas.drawText(
            text: "待命", x: cx, y: cy,
            size: mSp(m, 44.0), weight: DashFontWeight.heavy,
            color: withAlpha(pal.textPrimary, 0.86),
            align: DashTextAlign.center, glowColor: glow
        )
    }

    // 速度环：随车速填满
    let ringRadius = dMax(mPx(m, 58.0), dMin(heroH * 0.52, mPx(m, 104.0)))
    canvas.drawArc(cx: cx, cy: cy, radius: ringRadius,
                   startDeg: 0.0, endDeg: 360.0,
                   color: withAlpha(pal.textMuted, 0.16),
                   lineWidth: 2.0, cap: DashLineCap.round)
    if started {
        let sweepDeg = dClamp(ctx.fx.speedFrac, 0.0, 1.0) * 358.0
        let arcColor = mixColor(pulseCyan, pulseAmber, dClamp(ctx.fx.speedFrac, 0.0, 1.0))
        canvas.drawArc(cx: cx, cy: cy, radius: ringRadius,
                       startDeg: -90.0, endDeg: -90.0 + sweepDeg,
                       color: arcColor, lineWidth: 4.0, cap: DashLineCap.round)
    }

    // 导航视口（无导航时 0 像素折叠）
    drawNavViewportWidget(
        canvas: canvas,
        slot: stage.navSlot,
        slideOffsetX: stage.navSlideOffsetX,
        ctx: ctx,
        pal: pal,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    // 功率 / 纵向 G 共用读数
    drawSharedLoadReadoutWidget(
        canvas: canvas,
        slot: stage.midLoadSlot,
        ctx: ctx,
        pal: pal,
        skew: 0.0,
        showSubtitle: true
    )

    // 底部：时间 / 电压 / 单次里程
    let leftRect = stage.lowerLeftSlot.rect
    let rightRect = stage.lowerRightSlot.rect
    if hasPriorityTirePressure(ctx) {
        let span = dMax(120.0, rightRect.maxX - leftRect.minX)
        let tireWidth = dMin(span, mWx(m, 300.0))
        let tireRect = DashRect(x: leftRect.minX + (span - tireWidth) * 0.5,
                                y: leftRect.minY + mHy(m, 4.0),
                                width: tireWidth, height: mHy(m, 24.0))
        drawTirePressureWidget(canvas: canvas, rect: tireRect, ctx: ctx, pal: pal, showFrame: false)
    }

    let clockSlot = formatSingleMetric(kind: MetricKind.clock, ctx: ctx, pal: pal)
    let tripSlot = formatSingleMetric(kind: MetricKind.tripDistance, ctx: ctx, pal: pal)
    canvas.drawText(
        text: "\(clockSlot.value)",
        x: leftRect.minX, y: leftRect.midY,
        size: mSp(m, 19.0), weight: DashFontWeight.bold,
        color: withAlpha(pal.textPrimary, 0.94),
        align: DashTextAlign.left, monoDigits: true
    )
    canvas.drawText(
        text: "\(tripSlot.value)\(tripSlot.unit)",
        x: leftRect.minX, y: leftRect.midY + mHy(m, 22.0),
        size: mSp(m, 15.0), weight: DashFontWeight.semibold,
        color: withAlpha(pal.textMuted, 0.95),
        align: DashTextAlign.left, monoDigits: true
    )

    let bat = ctx.battery
    if let voltage = bat.voltageText {
        canvas.drawText(
            text: "\(voltage)",
            x: rightRect.maxX, y: rightRect.midY,
            size: mSp(m, 19.0), weight: DashFontWeight.bold,
            color: pal.accentPrimary,
            align: DashTextAlign.right, monoDigits: true
        )
    }
    if let percent = bat.percentText {
        canvas.drawText(
            text: "\(percent)",
            x: rightRect.maxX, y: rightRect.midY + mHy(m, 22.0),
            size: mSp(m, 15.0), weight: DashFontWeight.semibold,
            color: withAlpha(pal.textMuted, 0.95),
            align: DashTextAlign.right, monoDigits: true
        )
    }

    canvas.restore()
}
