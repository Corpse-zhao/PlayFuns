// Copyright (c) 2026 PlayFuns
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).
// 立绘为原创生成素材，不含第三方商标或影视作品图形。

import Foundation

// @ninebot-theme
// id: gundamrx78
// swiftCase: gundamRX78
// kotlinCase: GUNDAM_RX78
// tier: community
// order: 1200
// name: 光爆座舱
// shortTag: 机甲 HUD
// subtitle: 放射光爆 · 弧形表 · 机甲立绘
// description: 深蓝座舱底色上，放射状光爆以缓慢旋转与呼吸节奏向外扩张，上方弧形刻度表随车速点亮；左侧白色机甲立绘轻微浮动，中央大字号车速在骑行距离下依然清晰，底部以三个无框大数字呈现电压、电量与续航。
// author: @playfuns
// authorUrl: https://github.com/Corpse-zhao
// appearance: dark
// brands: all
// screens: all
// tags: mechanical, scifi
// entry: drawGundamRX78Theme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true

// MARK: - Palette

private let gbDeep = rgba(6.0, 18.0, 34.0)
private let gbDeep2 = rgba(12.0, 34.0, 58.0)
private let gbGrid = rgba(38.0, 110.0, 160.0)
private let gbWhite = rgba(242.0, 249.0, 255.0)
private let gbSilver = rgba(180.0, 204.0, 228.0)
private let gbCyan = rgba(86.0, 214.0, 255.0)
private let gbTeal = rgba(48.0, 196.0, 214.0)
private let gbGreen = rgba(92.0, 232.0, 146.0)
private let gbRed = rgba(214.0, 62.0, 52.0)
private let gbYellow = rgba(245.0, 198.0, 50.0)

private func gundamPalette() -> DashThemePalette {
    return DashThemePalette(
        isDark: true,
        bgPrimary: gbDeep,
        surfaceFill: gbDeep2,
        surfaceStroke: rgba(38.0, 110.0, 160.0, 0.55),
        trackFill: rgba(38.0, 110.0, 160.0, 0.35),
        textPrimary: gbWhite,
        textSecondary: gbSilver,
        textMuted: rgba(120.0, 148.0, 176.0),
        accentPrimary: gbCyan,
        accentSecondary: gbTeal,
        accentWarn: gbYellow,
        accentDanger: gbRed,
        accentRegen: gbGreen
    )
}

// MARK: - 网格

private func gundamGrid(canvas: DashCanvas, sp: DashScreenProfile, phase: Double) {
    let step = sp.width / 11.0
    let shift = dRem(phase * step * 2.0, step)
    let columns = 13
    for i in 0..<columns {
        let x = -step + toDouble(i) * step + shift
        canvas.drawLine(x1: x, y1: 0.0, x2: x, y2: sp.height,
                        color: withAlpha(gbGrid, 0.13), width: 1.0, cap: DashLineCap.butt)
    }
    let rows = 8
    for i in 0..<rows {
        let y = -step + toDouble(i) * step + shift * 0.6
        canvas.drawLine(x1: 0.0, y1: y, x2: sp.width, y2: y,
                        color: withAlpha(gbGrid, 0.13), width: 1.0, cap: DashLineCap.butt)
    }
}

// MARK: - 放射光爆

private func gundamBurst(canvas: DashCanvas, cx: Double, cy: Double,
                         span: Double, phase: Double, energy: Double) {
    let count = 52
    let rotation = phase * 2.0 * DASH_PI * 0.06
    for i in 0..<count {
        let angle = rotation + toDouble(i) * 2.0 * DASH_PI / toDouble(count)
        let inner = span * 0.03
        let wobble = 0.5 + 0.5 * dSin(toDouble(i) * 2.1 + phase * 2.0 * DASH_PI * 2.0)
        let reach = span * (0.42 + 0.22 * wobble) + energy * span * 0.10
        let fade = 0.5 + 0.5 * dSin(toDouble(i) * 2.7 + phase * 2.0 * DASH_PI * 2.6)
        let alpha = 0.06 + 0.12 * fade
        let x1 = cx + dCos(angle) * inner
        let y1 = cy + dSin(angle) * inner
        let x2 = cx + dCos(angle) * reach
        let y2 = cy + dSin(angle) * reach
        canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2,
                        color: withAlpha(gbWhite, alpha), width: 1.0, cap: DashLineCap.butt)
    }
}

// MARK: - 弧形表

private func gundamArc(canvas: DashCanvas, cx: Double, cy: Double,
                       rx: Double, ry: Double, frac: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: rx,
                   startDeg: 202.0, endDeg: 338.0,
                   color: withAlpha(gbGrid, 0.58),
                   lineWidth: 3.0, cap: DashLineCap.round)

    let ticks = 19
    for i in 0..<ticks {
        let t = toDouble(i) / toDouble(ticks - 1)
        let ang = (202.0 + (338.0 - 202.0) * t) * DASH_PI / 180.0
        let major = dRem(toDouble(i), 3.0) < 0.5
        let len = major ? 14.0 : 7.0
        let x1 = cx + dCos(ang) * rx
        let y1 = cy + dSin(ang) * ry
        let x2 = cx + dCos(ang) * (rx - len)
        let y2 = cy + dSin(ang) * (ry - len)
        canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2,
                        color: withAlpha(gbWhite, major ? 0.82 : 0.35),
                        width: major ? 3.0 : 1.0, cap: DashLineCap.round)
    }

    let sweep = dClamp(frac, 0.0, 1.0) * 136.0
    if sweep > 2.0 {
        canvas.drawArc(cx: cx, cy: cy, radius: rx,
                       startDeg: 202.0, endDeg: 202.0 + sweep,
                       color: withAlpha(gbCyan, 0.92),
                       lineWidth: 5.0, cap: DashLineCap.round)
    }
}

// MARK: - Entry

public func drawGundamRX78Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "gundamrx78",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let pal = gundamPalette()
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let sp = ctx.screen
    let phase = ctx.fx.ambientPhase

    let speedEnergy = dClamp(ctx.fx.speedFrac, 0.0, 1.0)
    let powerEnergy = dClamp(ctx.fx.loadOutFrac, 0.0, 1.0)
    let energy = dClamp(speedEnergy * 0.75 + powerEnergy * 0.45, 0.0, 1.0)

    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
                    color: pal.bgPrimary)
    canvas.drawRadialGlow(cx: sp.width * 0.5, cy: sp.height * 0.48,
                          radius: sp.width * 0.72,
                          innerColor: withAlpha(gbDeep2, 0.96),
                          outerColor: withAlpha(pal.bgPrimary, 1.0))

    gundamGrid(canvas: canvas, sp: sp, phase: phase)
    gundamBurst(canvas: canvas, cx: sp.width * 0.5, cy: sp.height * 0.48,
                span: sp.width * 0.56, phase: phase, energy: energy)

    let cx = sp.width * 0.5
    gundamArc(canvas: canvas, cx: cx, cy: sp.height * 0.49,
              rx: sp.width * 0.23, ry: sp.height * 0.24,
              frac: ctx.fx.speedFrac)

    let heroH = sp.height * 0.42
    canvas.drawImage(
        name: "mecha_hero",
        cx: sp.width * 0.115 + dSin(phase * 2.0 * DASH_PI * 0.7) * 1.6,
        cy: sp.height * 0.86,
        width: heroH * 0.698,
        height: heroH,
        anchorX: 0.5,
        anchorY: 1.0,
        rotationDeg: dSin(phase * 2.0 * DASH_PI * 0.5) * 0.6,
        scaleX: 1.0,
        scaleY: 1.0,
        alpha: 0.97,
        additive: false
    )

    canvas.save()
    canvas.clipOutKeepouts()

    let glow = rgba(0.0, 0.0, 0.0, 0.88)
    let speedValue = iMax(0, roundInt(s.speedKmh))
    canvas.drawText(
        text: "\(speedValue)",
        x: cx, y: sp.height * 0.43,
        size: dMin(sp.height * 0.31, sp.width * 0.24),
        weight: DashFontWeight.heavy,
        color: pal.textPrimary,
        align: DashTextAlign.center,
        monoDigits: true,
        glowColor: glow
    )
    canvas.drawText(
        text: "km/h", x: cx, y: sp.height * 0.60,
        size: sp.height * 0.031, weight: DashFontWeight.bold,
        color: withAlpha(pal.textSecondary, 0.92),
        align: DashTextAlign.center
    )
    canvas.drawText(
        text: "P", x: cx + sp.width * 0.165, y: sp.height * 0.595,
        size: sp.height * 0.046, weight: DashFontWeight.bold,
        color: withAlpha(gbCyan, 0.94),
        align: DashTextAlign.center
    )

    var statusText = "SYSTEM CHECK"
    var statusColor = gbSilver
    if speedValue > 0 {
        statusText = "ALL GREEN"
        statusColor = gbGreen
    }
    if speedValue >= 60 {
        statusText = "LAUNCH"
        statusColor = gbYellow
    }
    if ctx.fx.loadRegenFrac > 0.35 {
        statusText = "REGEN"
        statusColor = gbTeal
    }
    canvas.drawText(
        text: statusText, x: cx, y: sp.height * 0.105,
        size: sp.height * 0.032, weight: DashFontWeight.bold,
        color: withAlpha(statusColor, 0.92),
        align: DashTextAlign.center
    )

    drawNavViewportWidget(
        canvas: canvas,
        slot: stage.navSlot,
        slideOffsetX: stage.navSlideOffsetX,
        ctx: ctx,
        pal: pal,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    let labelSize = sp.height * 0.029
    let valueSize = sp.height * 0.062
    let rowY = sp.height * 0.875
    let valueY = sp.height * 0.945

    let bat = ctx.battery
    let voltageText = bat.voltageText ?? "--"
    let percentText = bat.percentText
    var rangeText = "--"
    if let range = s.vehicleRangeKm {
        rangeText = "\(iMax(0, roundInt(range)))km"
    }

    canvas.drawText(text: "电压", x: sp.width * 0.28, y: rowY,
                    size: labelSize, weight: DashFontWeight.medium,
                    color: withAlpha(gbSilver, 0.82), align: DashTextAlign.center)
    canvas.drawText(text: "\(voltageText)", x: sp.width * 0.28, y: valueY,
                    size: valueSize, weight: DashFontWeight.bold,
                    color: withAlpha(gbCyan, 0.96), align: DashTextAlign.center)

    canvas.drawText(text: "电量", x: sp.width * 0.50, y: rowY,
                    size: labelSize, weight: DashFontWeight.medium,
                    color: withAlpha(gbSilver, 0.82), align: DashTextAlign.center)
    canvas.drawText(text: "\(percentText)", x: sp.width * 0.50, y: valueY,
                    size: valueSize, weight: DashFontWeight.bold,
                    color: withAlpha(gbGreen, 0.96), align: DashTextAlign.center)

    canvas.drawText(text: "续航", x: sp.width * 0.72, y: rowY,
                    size: labelSize, weight: DashFontWeight.medium,
                    color: withAlpha(gbSilver, 0.82), align: DashTextAlign.center)
    canvas.drawText(text: "\(rangeText)", x: sp.width * 0.72, y: valueY,
                    size: valueSize, weight: DashFontWeight.bold,
                    color: withAlpha(gbTeal, 0.96), align: DashTextAlign.center)

    var powerText = "0 W"
    if let power = s.vehiclePowerWatts {
        powerText = "\(roundInt(power)) W"
    }
    canvas.drawText(
        text: powerText, x: sp.width * 0.965, y: sp.height * 0.075,
        size: sp.height * 0.030, weight: DashFontWeight.bold,
        color: withAlpha(gbCyan, 0.90),
        align: DashTextAlign.right
    )

    canvas.restore()
}
