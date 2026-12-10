// Copyright (c) 2026 小刘不柒糖 <https://github.com/wsxlma>
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).

import Foundation

// @ninebot-theme
// id: ridedash
// swiftCase: ridedash
// kotlinCase: RIDEDASH
// tier: community
// order: 1090
// name: RIDE DASH
// shortTag: EVA 仪表
// subtitle: 蜂巢网格 · 斜纹警示带 · 自绘切角数字 · 档位六边形
// description: 1:1 复刻 RIDE DASH OS v0.5-EVA 原型：尖顶蜂巢网格、上下斜纹警示带、自绘切角斜体数字（幽灵零补位）、档位双线六边形、输出与量程条、胎压与同步曲线底栏；警告、超载、驻车三种全屏状态按功率、氮气与整车电源触发，5 寸实机自动避开顶部状态栏与右上悬浮框。
// author: @小刘不柒糖
// authorUrl: https://github.com/wsxlma
// appearance: dark
// brands: all
// screens: all
// tags: scifi, mechanical, racing
// entry: drawRideDashTheme
// nitroEntry: drawRideDashNitroEffect
// nitroOpaqueTakeover: true
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true
// usesGear: true

// MARK: - Community Theme: RIDE DASH (EVA-style prototype replica)
// Auto-synced to Android Kotlin via `Tools/sync_themes.py`.
//
// 设计基准为 848x480（视频原型换算），全部坐标写在设计空间内，绘制时用一次
// `canvas.scale` 映射到实际屏幕；5 寸实机（顶部 44px 状态栏 + 右上 642..844 x 44..260
// 悬浮框）走遮挡重排分支，其余屏幕走原型的原始版式。

// MARK: - 调色板

private struct RdPalette {
    let bg: DashColor
    let orange: DashColor
    let orangeDim: DashColor
    let green: DashColor
    let purple: DashColor
    let purpleBar: DashColor
    let purpleText: DashColor
    let white: DashColor
    let ghost: DashColor
    let blue: DashColor
    let red: DashColor
    let hexLine: DashColor
    let hexFill: DashColor
    let hexAccentFill: DashColor
    let band: DashColor
    let track: DashColor
    let trackLine: DashColor
}

private func rdPalette() -> RdPalette {
    return RdPalette(
        bg: rgba(13.0, 5.0, 20.0),
        orange: rgba(242.0, 145.0, 51.0),
        orangeDim: rgba(206.0, 128.0, 48.0),
        green: rgba(120.0, 235.0, 40.0),
        purple: rgba(178.0, 134.0, 220.0),
        purpleBar: rgba(136.0, 52.0, 204.0),
        purpleText: rgba(151.0, 108.0, 188.0),
        white: rgba(238.0, 229.0, 214.0),
        ghost: rgba(45.0, 33.0, 48.0),
        blue: rgba(70.0, 145.0, 215.0),
        red: rgba(224.0, 62.0, 62.0),
        hexLine: rgba(178.0, 134.0, 220.0, 0.06),
        hexFill: rgba(238.0, 229.0, 214.0, 0.29),
        hexAccentFill: rgba(242.0, 145.0, 51.0, 0.06),
        band: rgba(242.0, 145.0, 51.0, 0.28),
        track: rgba(255.0, 240.0, 220.0, 0.06),
        trackLine: rgba(255.0, 240.0, 220.0, 0.11)
    )
}

private func rdThemePalette() -> DashThemePalette {
    return DashThemePalette(
        isDark: true,
        bgPrimary: rgba(13.0, 5.0, 20.0),
        surfaceFill: rgba(22.0, 11.0, 34.0, 0.86),
        surfaceStroke: rgba(242.0, 145.0, 51.0, 0.55),
        trackFill: rgba(255.0, 240.0, 220.0, 0.14),
        textPrimary: rgba(238.0, 229.0, 214.0),
        textSecondary: rgba(214.0, 204.0, 190.0),
        textMuted: rgba(158.0, 148.0, 140.0),
        accentPrimary: rgba(242.0, 145.0, 51.0),
        accentSecondary: rgba(178.0, 134.0, 220.0),
        accentWarn: rgba(255.0, 174.0, 60.0),
        accentDanger: rgba(255.0, 84.0, 78.0),
        accentRegen: rgba(120.0, 235.0, 40.0)
    )
}

// MARK: - 数字字形表
// 单位 = 参考高 100（视频裁剪 px 归一化），y=0 为字形顶；outer 逆时针、holes 顺时针，
// holes 以「点数 + 坐标」分段存储，配合非零绕向填充出内孔。

private struct RdGlyph {
    let outer: [Double]
    let holes: [Double]
    let w: Double
    let inkLeft: Double
}

private let rdAdvance: Double = 46.0
private let rdGhostBias: Double = 0.65
private let rdDotAdvance: Double = 18.5
private let rdDotSize: Double = 9.0
private let rdDotY: Double = 86.0
private let rdFontScale: Double = 1.15
private let rdNitroFontScale: Double = 1.10

// 全主题文字统一放大 1.15 倍；所有 drawText 调用均经此出口，避免局部遗漏。
private func rdText(
    canvas: DashCanvas,
    text: String,
    x: Double,
    y: Double,
    size: Double,
    weight: DashFontWeight,
    color: DashColor,
    align: DashTextAlign,
    monoDigits: Bool = false,
    glowColor: DashColor? = nil,
    skew: Double = 0.0,
    kern: Double = 0.0,
    strokeColor: DashColor? = nil,
    strokeWidthPercent: Double = 0.0
) {
    canvas.drawText(
        text: text, x: x, y: y, size: size * rdFontScale, weight: weight, color: color, align: align,
        monoDigits: monoDigits, glowColor: glowColor, skew: skew, kern: kern,
        strokeColor: strokeColor, strokeWidthPercent: strokeWidthPercent
    )
}

// 氮气页按实机反馈单独使用 1.10 倍；主界面与其余场景仍保持 1.15 倍。
private func rdNitroText(
    canvas: DashCanvas,
    text: String,
    x: Double,
    y: Double,
    size: Double,
    weight: DashFontWeight,
    color: DashColor,
    align: DashTextAlign,
    skew: Double = 0.0,
    kern: Double = 0.0
) {
    canvas.drawText(
        text: text, x: x, y: y, size: size * rdNitroFontScale, weight: weight, color: color, align: align,
        skew: skew, kern: kern
    )
}

private let rdGlyphs: [RdGlyph] = [
    RdGlyph(
        outer: [41.29, 86.33, 26.01, 99.73, 0.00, 99.73, 12.33, 13.14, 27.88, 0.00, 53.08, 0.00],
        holes: [8.0, 30.56, 11.53, 22.79, 18.23, 13.67, 81.50, 13.67, 88.20, 23.06, 88.20, 30.56, 81.77, 39.68, 17.16, 39.41, 11.53],
        w: 53.08,
        inkLeft: -0.00
    ),
    RdGlyph(
        outer: [11.80, 92.23, 10.99, 93.83, 0.27, 93.83, 9.92, 24.13, 9.38, 18.50, 3.49, 11.26, 16.35, 0.27, 24.40, 0.27],
        holes: [0.0],
        w: 24.13,
        inkLeft: 16.78
    ),
    RdGlyph(
        outer: [47.45, 46.11, 36.73, 56.03, 20.38, 56.03, 17.43, 58.45, 13.94, 81.50, 13.94, 88.74, 35.39, 88.74, 33.78, 100.27, 0.27, 100.54, 6.70, 53.89, 17.16, 44.50, 33.24, 44.50, 36.73, 41.55, 40.21, 12.06, 18.77, 11.80, 20.11, 0.27, 53.35, 0.00],
        holes: [0.0],
        w: 53.08,
        inkLeft: 0.08
    ),
    RdGlyph(
        outer: [35.39, 86.33, 20.11, 99.73, 0.00, 99.73, 1.61, 88.20, 17.16, 88.20, 24.66, 81.77, 27.61, 56.03, 14.48, 55.76, 16.09, 44.24, 29.22, 44.24, 30.03, 43.43, 33.78, 18.23, 33.51, 11.53, 12.33, 11.53, 13.67, 1.34, 14.48, 0.00, 47.18, 0.00],
        holes: [0.0],
        w: 47.18,
        inkLeft: 6.25
    ),
    RdGlyph(
        outer: [42.63, 7.51, 35.66, 54.69, 35.66, 58.45, 39.14, 58.45, 37.80, 69.44, 33.51, 69.97, 30.29, 93.57, 19.03, 93.83, 21.72, 69.97, 0.00, 69.44, 31.10, 5.36, 32.71, 4.29, 42.09, 5.90],
        holes: [5.0, 19.30, 54.42, 19.57, 58.71, 23.06, 58.71, 24.13, 57.37, 25.20, 42.63],
        w: 42.63,
        inkLeft: 2.02
    ),
    RdGlyph(
        outer: [39.95, 11.53, 17.69, 12.06, 13.94, 38.61, 14.21, 44.24, 31.90, 44.24, 39.95, 53.62, 35.39, 86.33, 20.11, 99.73, 0.00, 99.73, 1.61, 88.20, 17.16, 88.20, 24.66, 81.77, 27.35, 62.73, 27.35, 57.91, 25.47, 55.76, 0.27, 55.50, 8.04, 0.27, 41.29, 0.27],
        holes: [0.0],
        w: 41.29,
        inkLeft: 6.09
    ),
    RdGlyph(
        outer: [45.84, 11.53, 30.83, 11.53, 22.79, 18.23, 19.84, 38.61, 20.11, 44.24, 47.18, 44.24, 39.41, 99.73, 0.00, 99.73, 12.06, 13.40, 27.61, 0.00, 46.92, 0.00],
        holes: [5.0, 13.67, 81.50, 13.67, 87.94, 29.22, 88.20, 33.51, 56.03, 17.96, 55.76],
        w: 47.18,
        inkLeft: 0.20
    ),
    RdGlyph(
        outer: [38.61, 24.93, 10.46, 95.17, 0.00, 92.49, 25.74, 28.15, 28.42, 16.89, 28.15, 11.53, 6.97, 11.53, 9.12, 0.00, 42.09, 0.27],
        holes: [0.0],
        w: 42.09,
        inkLeft: 11.36
    ),
    RdGlyph(
        outer: [41.29, 86.33, 26.01, 99.73, 0.00, 99.73, 12.06, 13.40, 27.61, 0.00, 53.35, 0.27],
        holes: [7.0, 17.43, 56.03, 13.40, 83.65, 13.67, 88.20, 23.06, 88.20, 30.56, 81.77, 33.51, 61.13, 33.24, 55.76, 8.0, 30.03, 11.80, 22.79, 18.23, 19.84, 38.87, 20.11, 44.24, 35.12, 44.24, 35.92, 43.43, 39.68, 16.89, 39.41, 11.53],
        w: 53.35,
        inkLeft: 0.13
    ),
    RdGlyph(
        outer: [45.84, 11.53, 37.27, 71.58, 36.46, 72.12, 35.12, 86.33, 19.84, 99.73, 0.00, 99.73, 1.34, 88.20, 16.89, 88.20, 24.40, 81.77, 27.35, 60.86, 27.08, 55.76, 0.00, 55.50, 7.77, 0.27, 46.65, 0.00],
        holes: [6.0, 17.16, 13.67, 13.67, 43.97, 29.22, 44.24, 31.64, 31.64, 33.51, 11.80, 18.23, 11.53],
        w: 46.65,
        inkLeft: 6.13
    ),
]

// MARK: - 档位映射（配色与标签沿用仓库 GearShiftTheme.resolveGearDomain）

private struct RdGear {
    let key: String
    let englishTag: String
    let chineseTag: String
    let primary: DashColor
    let secondary: DashColor
}

private func rdResolveGear(label: String) -> RdGear {
    if label == "A" {
        return RdGear(key: "A", englishTag: "ASSIST", chineseTag: "助力推行", primary: rgba(168.0, 214.0, 255.0), secondary: rgba(102.0, 146.0, 224.0))
    }
    if label == "E" || label == "1" {
        return RdGear(key: "E", englishTag: "ECO", chineseTag: "节能续航", primary: rgba(36.0, 226.0, 168.0), secondary: rgba(18.0, 182.0, 206.0))
    }
    if label == "D" || label == "2" {
        return RdGear(key: "D", englishTag: "DRIVE", chineseTag: "城市巡航", primary: rgba(28.0, 206.0, 255.0), secondary: rgba(56.0, 124.0, 255.0))
    }
    if label == "S" || label == "3" {
        return RdGear(key: "S", englishTag: "SPORT", chineseTag: "运动狂飙", primary: rgba(255.0, 72.0, 42.0), secondary: rgba(255.0, 152.0, 36.0))
    }
    if label == "4" {
        return RdGear(key: "4", englishTag: "TURBO", chineseTag: "狂暴四档", primary: rgba(248.0, 38.0, 102.0), secondary: rgba(255.0, 102.0, 52.0))
    }
    if label == "X1" {
        return RdGear(key: "X1", englishTag: "CUSTOM X1", chineseTag: "极客一档", primary: rgba(172.0, 84.0, 255.0), secondary: rgba(238.0, 68.0, 202.0))
    }
    if label == "X2" {
        return RdGear(key: "X2", englishTag: "CUSTOM X2", chineseTag: "极客二档", primary: rgba(255.0, 194.0, 52.0), secondary: rgba(244.0, 76.0, 128.0))
    }
    if label == "R" {
        return RdGear(key: "R", englishTag: "REVERSE", chineseTag: "倒车模式", primary: rgba(255.0, 92.0, 92.0), secondary: rgba(255.0, 168.0, 64.0))
    }
    if label == "N" {
        return RdGear(key: "N", englishTag: "NEUTRAL", chineseTag: "驻车空挡", primary: rgba(154.0, 186.0, 218.0), secondary: rgba(92.0, 138.0, 208.0))
    }
    if strLen(label) > 0 {
        return RdGear(key: label, englishTag: "GEAR " + label, chineseTag: "动力档位", primary: rgba(164.0, 92.0, 255.0), secondary: rgba(56.0, 204.0, 255.0))
    }
    return RdGear(key: "", englishTag: "STANDBY", chineseTag: "待连蓝牙档位", primary: rgba(46.0, 198.0, 242.0), secondary: rgba(96.0, 128.0, 244.0))
}

// MARK: - 版式（设计空间 848x480）

private struct RdLayout {
    let bandTopY: Double
    let bandTopH: Double
    let statusCy: Double
    let readyCx: Double
    let readyCy: Double
    let tempRightX: Double
    let iconX: Double
    let gearCx: Double
    let gearCy: Double
    let gearR: Double
    let gearLabelY: Double
    let outRightX: Double
    let outLabelX: Double
    let rangeX0: Double
    let rangeX1: Double
    let rangeY0: Double
    let rangeY1: Double
    let alertTopY: Double
    let alertTopH: Double
    let bannerX0: Double
    let bootShiftX: Double
}

private func rdLayout(sp: DashScreenProfile, uni: Double, offX: Double, offY: Double) -> RdLayout {
    let topShift = (sp.topInset - offY) / uni

    var reflow = false
    var keepX0 = 642.0
    var keepY1 = 260.0
    if sp.floatingAnchor == KeepoutAnchor.topRight {
        if let fk = sp.floatingKeepout {
            reflow = true
            keepX0 = (fk.minX - offX) / uni
            keepY1 = (fk.maxY - offY) / uni
        }
    }

    if reflow {
        let bandY = dMax(30.8, topShift + 2.0)
        let bandH = 18.0
        let statusCy = bandY + bandH + 17.0
        let gearCy = keepY1 + 62.0
        return RdLayout(
            bandTopY: bandY,
            bandTopH: bandH,
            statusCy: statusCy,
            readyCx: 424.0,
            readyCy: statusCy,
            tempRightX: keepX0 - 42.0,
            iconX: keepX0 - 30.0,
            gearCx: keepX0 + 54.0,
            gearCy: gearCy,
            gearR: 51.4,
            gearLabelY: gearCy + 66.0,
            outRightX: keepX0 - 28.0,
            outLabelX: keepX0 - 81.0,
            rangeX0: 776.0,
            rangeX1: 812.0,
            rangeY0: keepY1 + 6.0,
            rangeY1: 406.0,
            alertTopY: dMax(20.0, topShift + 2.0),
            alertTopH: 74.0,
            bannerX0: dMax(20.0, keepX0 - 474.0),
            bootShiftX: dMin(0.0, keepX0 - 8.0 - 784.0)
        )
    }

    let shift = dMax(0.0, topShift - 2.0)
    let bandY = 30.8 + shift
    let statusCy = 16.2 + shift
    return RdLayout(
        bandTopY: bandY,
        bandTopH: 20.8,
        statusCy: statusCy,
        readyCx: 424.0,
        readyCy: 15.5 + shift,
        tempRightX: 792.0,
        iconX: 807.3,
        gearCx: 665.0,
        gearCy: 162.6,
        gearR: 51.4,
        gearLabelY: 208.7,
        outRightX: 653.8,
        outLabelX: 602.4,
        rangeX0: 776.0,
        rangeX1: 813.0,
        rangeY0: 35.0 + shift,
        rangeY1: 408.0,
        alertTopY: 20.0 + shift,
        alertTopH: 87.0,
        bannerX0: 185.0,
        bootShiftX: 0.0
    )
}

// MARK: - 基础绘制

private func rdHexagonPath(cx: Double, cy: Double, r: Double) -> DashPath {
    let p = DashPath()
    var i = 0
    while i < 6 {
        let a = (-90.0 + 60.0 * toDouble(i)) * DASH_PI / 180.0
        let x = cx + r * dCos(a)
        let y = cy + r * dSin(a)
        if i == 0 {
            p.moveTo(x, y)
        } else {
            p.lineTo(x, y)
        }
        i += 1
    }
    p.close()
    return p
}

// 蜂巢背景几何缓存：同尺寸下网格只构建一次，逐帧扩散波复用单元格表。
// 未缓存前每帧要重算 204 个蜂窝的三角/哈希并重建 3 条网格路径，是主界面最大的单帧开销。
private final class RdHexGeom {
    var w: Double = -1.0
    var h: Double = -1.0
    var accentOn: Bool = false
    var ready: Bool = false
    var cells: Int = 0
    var gridPath: DashPath = DashPath()
    var accentPath: DashPath = DashPath()
    var accentFill: DashPath = DashPath()
    var cx: [Double] = []
    var cy: [Double] = []
    var dist: [Double] = []
    var wob: [Double] = []
}

private var rdHexGeom = RdHexGeom()

private func rdHexBuild(w: Double, h: Double, accentOn: Bool) {
    let g = RdHexGeom()
    let r = 32.56
    let colW = 56.4
    let rowH = 48.75
    let cols = ceilInt(w / colW) + 2
    let rows = ceilInt(h / rowH) + 2
    let centerX = w * 0.5
    let centerY = h * 0.5
    let grid = DashPath()
    let accents = DashPath()
    let fills = DashPath()
    var row = 0
    while row < rows {
        var col = 0
        while col < cols {
            let cx = toDouble(col) * colW + (row % 2 == 1 ? colW * 0.5 : 0.0) - colW * 0.5
            let cy = toDouble(row) * rowH - rowH
            let seed = row * 37 + col * 11
            let isAccent = accentOn && hashUnit(seed, 7) > 0.92
            var i = 0
            while i < 6 {
                let a = (-90.0 + 60.0 * toDouble(i)) * DASH_PI / 180.0
                let x = cx + r * dCos(a)
                let y = cy + r * dSin(a)
                if isAccent {
                    if i == 0 {
                        accents.moveTo(x, y)
                    } else {
                        accents.lineTo(x, y)
                    }
                } else {
                    if i == 0 {
                        grid.moveTo(x, y)
                    } else {
                        grid.lineTo(x, y)
                    }
                }
                i += 1
            }
            if isAccent {
                accents.close()
                var f = 0
                while f < 6 {
                    let af = (-90.0 + 60.0 * toDouble(f)) * DASH_PI / 180.0
                    let fx = cx + (r - 1.0) * dCos(af)
                    let fy = cy + (r - 1.0) * dSin(af)
                    if f == 0 {
                        fills.moveTo(fx, fy)
                    } else {
                        fills.lineTo(fx, fy)
                    }
                    f += 1
                }
                fills.close()
            } else {
                grid.close()
            }
            g.cx.append(cx)
            g.cy.append(cy)
            let ax = dAbs(cx - centerX)
            let ay = dAbs(cy - centerY)
            g.dist.append(dMax(ax, ay) * 0.9604 + dMin(ax, ay) * 0.3978)
            g.wob.append(0.82 + 0.18 * hashUnit(seed, 19))
            col += 1
        }
        row += 1
    }
    g.gridPath = grid
    g.accentPath = accents
    g.accentFill = fills
    g.cells = g.cx.count
    g.w = w
    g.h = h
    g.accentOn = accentOn
    g.ready = true
    rdHexGeom = g
}

private func rdHexEnsure(w: Double, h: Double, accentOn: Bool) {
    if rdHexGeom.ready && rdHexGeom.w == w && rdHexGeom.h == h && rdHexGeom.accentOn == accentOn {
        return
    }
    rdHexBuild(w: w, h: h, accentOn: accentOn)
}

private func rdHexGrid(canvas: DashCanvas, w: Double, h: Double, line: DashColor, accent: DashColor, accentFill: DashColor) {
    // accent 通道全透明时不参与几何分配（否则这些蜂窝会从底网格里被挖掉，形成暗洞）。
    let accentOn = accent.a > 0.004 || accentFill.a > 0.004
    rdHexEnsure(w: w, h: h, accentOn: accentOn)
    if accentOn {
        canvas.fillPath(path: rdHexGeom.accentFill, color: accentFill)
        canvas.strokePath(path: rdHexGeom.accentPath, color: accent, lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    }
    canvas.strokePath(path: rdHexGeom.gridPath, color: line, lineWidth: 1.1, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
}

// 径向蜂巢波：默认向外扩散；能量回收传入 inward=true，亮度波从外圈逐圈向内收拢。
// 与旧版相比：命中单元表（不再逐帧算三角与哈希）、填充与描边共用同一条路径，
// 单个发光蜂窝的路径指令从 12 条降到 6 条，整帧绘制指令少一半。
private func rdHexWave(
    canvas: DashCanvas,
    w: Double,
    h: Double,
    phase: Double,
    strength: Double,
    band: Double,
    color: DashColor,
    inward: Bool = false
) {
    if strength <= 0.006 {
        return
    }
    rdHexEnsure(w: w, h: h, accentOn: rdHexGeom.accentOn)
    if rdHexGeom.cells <= 0 {
        return
    }
    let rr = 32.56 - 0.8
    var ux: [Double] = []
    var uy: [Double] = []
    var vi = 0
    while vi < 6 {
        let a = (-90.0 + 60.0 * toDouble(vi)) * DASH_PI / 180.0
        ux.append(rr * dCos(a))
        uy.append(rr * dSin(a))
        vi += 1
    }
    let fill0 = DashPath()
    let fill1 = DashPath()
    let fill2 = DashPath()
    var n0 = 0
    var n1 = 0
    var n2 = 0
    let n = rdHexGeom.cells
    var k = 0
    while k < n {
        let dist = rdHexGeom.dist[k]
        let directedPhase = inward ? phase + dist / 230.0 : phase - dist / 230.0
        let tail = dRem(directedPhase + 20.0, 1.0)
        if tail < band {
            let glowRaw = (1.0 - tail / band) * strength
            if glowRaw > 0.025 {
                let cx = rdHexGeom.cx[k]
                let cy = rdHexGeom.cy[k]
                let glow = glowRaw * rdHexGeom.wob[k]
                let bucket = glow >= 0.48 ? 2 : (glow >= 0.18 ? 1 : 0)
                var i = 0
                while i < 6 {
                    let x = cx + ux[i]
                    let y = cy + uy[i]
                    if bucket == 2 {
                        if i == 0 {
                            fill2.moveTo(x, y)
                        } else {
                            fill2.lineTo(x, y)
                        }
                    } else if bucket == 1 {
                        if i == 0 {
                            fill1.moveTo(x, y)
                        } else {
                            fill1.lineTo(x, y)
                        }
                    } else {
                        if i == 0 {
                            fill0.moveTo(x, y)
                        } else {
                            fill0.lineTo(x, y)
                        }
                    }
                    i += 1
                }
                if bucket == 2 {
                    fill2.close()
                    n2 += 1
                } else if bucket == 1 {
                    fill1.close()
                    n1 += 1
                } else {
                    fill0.close()
                    n0 += 1
                }
            }
        }
        k += 1
    }
    if n0 > 0 {
        canvas.fillPath(path: fill0, color: withAlpha(color, 0.07 * strength))
        canvas.strokePath(path: fill0, color: withAlpha(color, 0.28 * strength), lineWidth: 1.3, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    }
    if n1 > 0 {
        canvas.fillPath(path: fill1, color: withAlpha(color, 0.14 * strength))
        canvas.strokePath(path: fill1, color: withAlpha(color, 0.56 * strength), lineWidth: 1.6, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    }
    if n2 > 0 {
        canvas.fillPath(path: fill2, color: withAlpha(color, 0.24 * strength))
        canvas.strokePath(path: fill2, color: withAlpha(color, 0.88 * strength), lineWidth: 2.0, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    }
}

private func rdHazardBand(canvas: DashCanvas, x: Double, y: Double, w: Double, h: Double, color: DashColor, period: Double, stripe: Double) {
    let p = DashPath()
    let slant = h
    var i = 0
    let n = ceilInt((w + h * 2.0) / period) + 2
    while i < n {
        let x0 = x - h + toDouble(i) * period
        p.moveTo(x0, y + h)
        p.lineTo(x0 + stripe, y + h)
        p.lineTo(x0 + stripe + slant, y)
        p.lineTo(x0 + slant, y)
        p.close()
        i += 1
    }
    canvas.fillPath(path: p, color: color)
}

private func rdScanlines(canvas: DashCanvas, x: Double, y: Double, w: Double, h: Double, color: DashColor, period: Double, thick: Double) {
    let p = DashPath()
    var yy = y + period * 0.5
    while yy < y + h {
        p.addRect(DashRect(x: x, y: yy, width: w, height: thick))
        yy += period
    }
    canvas.fillPath(path: p, color: color)
}

private func rdGlyphPath(g: RdGlyph, ox: Double, oy: Double, u: Double) -> DashPath {
    let p = DashPath()
    var i = 0
    while i < g.outer.count {
        let x = ox + g.outer[i] * u
        let y = oy + g.outer[i + 1] * u
        if i == 0 {
            p.moveTo(x, y)
        } else {
            p.lineTo(x, y)
        }
        i += 2
    }
    p.close()
    var idx = 0
    while idx < g.holes.count {
        let cnt = toInt(g.holes[idx])
        idx += 1
        if cnt > 0 {
            var k = 0
            while k < cnt {
                let x = ox + g.holes[idx] * u
                let y = oy + g.holes[idx + 1] * u
                if k == 0 {
                    p.moveTo(x, y)
                } else {
                    p.lineTo(x, y)
                }
                idx += 2
                k += 1
            }
            p.close()
        }
    }
    return p
}

private func rdDigitCount(_ v: Int) -> Int {
    var n = 1
    var t = v
    while t >= 10 {
        t = t / 10
        n += 1
    }
    return n
}

private func rdDigitAt(_ v: Int, _ pos: Int) -> Int {
    var t = v
    var i = 0
    while i < pos {
        t = t / 10
        i += 1
    }
    return t % 10
}

private func rdDrawGlyph(canvas: DashCanvas, d: Int, pen: Double, top: Double, u: Double, color: DashColor) {
    let g = rdGlyphs[iClamp(d, 0, 9)]
    let path = rdGlyphPath(g: g, ox: pen + g.inkLeft * u, oy: top, u: u)
    canvas.fillPath(path: path, color: color)
}

/// 右对齐数字组：前导用幽灵零补足 `cells` 格，亮数字按 advance 回推。
private func rdDrawIntGroup(
    canvas: DashCanvas,
    value: Int,
    cells: Int,
    rightX: Double,
    top: Double,
    u: Double,
    bright: DashColor,
    ghost: DashColor,
    scan: DashColor,
    fontScale: Double = rdFontScale
) {
    let drawU = u * fontScale
    let drawTop = top - (drawU - u) * 50.0
    let v = iMax(0, value)
    let digits = iMin(cells, rdDigitCount(v))
    let ghosts = iMax(0, cells - digits)
    let last = rdDigitAt(v, 0)
    let gLast = rdGlyphs[last]
    var pen = rightX - (gLast.inkLeft + gLast.w) * drawU
    var pens: [Double] = []
    pens.append(pen)
    var i = 1
    while i < digits {
        pen -= rdAdvance * drawU
        pens.append(pen)
        i += 1
    }
    let firstBrightPen = pens[pens.count - 1]
    var gi = 0
    while gi < ghosts {
        let gpen = firstBrightPen - toDouble(ghosts - gi) * rdAdvance * drawU - rdGhostBias * drawU
        rdDrawGlyph(canvas: canvas, d: 0, pen: gpen, top: drawTop, u: drawU, color: ghost)
        gi += 1
    }
    var k = 0
    while k < digits {
        rdDrawGlyph(canvas: canvas, d: rdDigitAt(v, k), pen: pens[k], top: drawTop, u: drawU, color: bright)
        k += 1
    }
    if ghosts < cells {
        let leftX = firstBrightPen + rdGlyphs[rdDigitAt(v, digits - 1)].inkLeft * drawU
        rdScanlines(canvas: canvas, x: leftX - 2.0, y: drawTop, w: rightX - leftX + 4.0, h: 100.0 * drawU, color: scan, period: 2.8, thick: 1.3)
    }
}

/// 右对齐「整数.小数」读数（无幽灵零），小数点按原型比例绘制。
private func rdDrawDecimal(
    canvas: DashCanvas,
    whole: Int,
    frac: Int,
    rightX: Double,
    top: Double,
    u: Double,
    color: DashColor,
    negative: Bool = false
) {
    let drawU = u * rdFontScale
    let drawTop = top - (drawU - u) * 50.0
    let w = iMax(0, whole)
    let digits = rdDigitCount(w)
    let gLast = rdGlyphs[iClamp(frac, 0, 9)]
    var pen = rightX - (gLast.inkLeft + gLast.w) * drawU
    rdDrawGlyph(canvas: canvas, d: iClamp(frac, 0, 9), pen: pen, top: drawTop, u: drawU, color: color)
    let dotPen = pen - rdDotAdvance * drawU
    canvas.fillRect(
        rect: DashRect(x: dotPen + 2.0 * drawU, y: drawTop + rdDotY * drawU, width: rdDotSize * drawU, height: rdDotSize * drawU),
        color: color
    )
    pen = dotPen - rdAdvance * drawU
    var i = 0
    while i < digits {
        rdDrawGlyph(canvas: canvas, d: rdDigitAt(w, i), pen: pen, top: drawTop, u: drawU, color: color)
        pen -= rdAdvance * drawU
        i += 1
    }
    // 负号（回收）：横杠贴在整数左侧，不改变右对齐基准。
    if negative {
        let minusW = rdAdvance * 0.46 * drawU
        let minusH = 8.0 * drawU
        canvas.fillRect(
            rect: DashRect(x: pen + 4.0 * drawU, y: drawTop + 46.0 * drawU, width: minusW, height: minusH),
            color: color
        )
    }
}

private func rdParallelogram(canvas: DashCanvas, x: Double, y: Double, w: Double, h: Double, slant: Double, color: DashColor) {
    let p = DashPath()
    p.moveTo(x, y + h)
    p.lineTo(x + w, y + h)
    p.lineTo(x + w + slant, y)
    p.lineTo(x + slant, y)
    p.close()
    canvas.fillPath(path: p, color: color)
}

private func rdSignalBars(canvas: DashCanvas, x: Double, y: Double, level: Int, color: DashColor, dim: DashColor) {
    var i = 0
    while i < 4 {
        let bh = 5.0 + 4.0 * toDouble(i)
        let bx = x + toDouble(i) * 3.6
        let by = y - bh
        let on = i < level
        canvas.fillRect(rect: DashRect(x: bx, y: by, width: 2.4, height: bh), color: on ? color : dim)
        i += 1
    }
}

private func rdBluetoothIcon(canvas: DashCanvas, cx: Double, cy: Double, color: DashColor) {
    let p = DashPath()
    p.moveTo(cx - 3.6, cy - 4.2)
    p.lineTo(cx + 3.6, cy + 4.2)
    p.lineTo(cx, cy + 8.0)
    p.lineTo(cx, cy - 8.0)
    p.lineTo(cx + 3.6, cy - 4.2)
    p.lineTo(cx - 3.6, cy + 4.2)
    canvas.strokePath(path: p, color: color, lineWidth: 1.6, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
}

private func rdListIcon(canvas: DashCanvas, x: Double, y: Double, color: DashColor) {
    canvas.fillCircle(cx: x + 2.6, cy: y, radius: 2.6, color: color)
    var i = 0
    while i < 3 {
        let ly = y - 4.2 + toDouble(i) * 4.2
        canvas.drawLine(x1: x + 6.4, y1: ly, x2: x + 14.0, y2: ly, color: color, width: 1.6, cap: DashLineCap.butt)
        i += 1
    }
}

// MARK: - 顶部状态行

private func rdStatusRow(
    canvas: DashCanvas,
    lay: RdLayout,
    pal: RdPalette,
    clock: String,
    tempText: String,
    ready: Bool,
    signalLevel: Int,
    bleOn: Bool
) {
    let cy = lay.statusCy
    rdText(canvas: canvas,
        text: clock, x: 15.8, y: cy,
        size: 25.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.left, skew: -0.20
    )
    rdSignalBars(canvas: canvas, x: 112.5, y: cy + 8.0, level: signalLevel, color: pal.orange, dim: withAlpha(pal.orange, 0.28))
    rdBluetoothIcon(canvas: canvas, cx: 145.0, cy: cy, color: bleOn ? pal.blue : withAlpha(pal.blue, 0.30))

    if ready {
        rdParallelogram(canvas: canvas, x: lay.readyCx - 62.0, y: lay.readyCy - 14.0, w: 118.0, h: 28.0, slant: 6.7, color: pal.green)
        rdText(canvas: canvas,
            text: "READY", x: lay.readyCx + 3.0, y: lay.readyCy,
            size: 21.0, weight: DashFontWeight.heavy, color: rgba(4.0, 22.0, 6.0),
            align: DashTextAlign.center, kern: 2.2
        )
    }

    rdText(canvas: canvas,
        text: tempText, x: lay.tempRightX, y: cy,
        size: 25.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.right, skew: -0.20
    )
    rdListIcon(canvas: canvas, x: lay.iconX, y: cy, color: pal.blue)
}

// MARK: - 左侧电量块

private func rdLeftBlock(
    canvas: DashCanvas,
    pal: RdPalette,
    pct: Int,
    hasPct: Bool,
    voltText: String,
    rangeKm: Double,
    hasRange: Bool,
    nitroPct: Double,
    hasNitro: Bool,
    powerFrac: Double
) {
    rdText(canvas: canvas,
        text: "內部電源", x: 74.0, y: 110.0,
        size: 14.0, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "BATTERY", x: 145.0, y: 110.5,
        size: 10.0, weight: DashFontWeight.bold, color: pal.orangeDim,
        align: DashTextAlign.left, kern: 0.6
    )
    if strLen(voltText) > 0 {
        // 电压独立上移一行，避免放大后与 BATTERY 及主车速幽灵数字争抢同一行。
        rdText(canvas: canvas,
            text: voltText, x: 171.0, y: 88.0,
            size: 15.0, weight: DashFontWeight.heavy, color: pal.orangeDim,
            align: DashTextAlign.left, kern: 0.4
        )
    }

    // 功率标签 + 左缘竖条
    rdText(canvas: canvas,
        text: "功率", x: 12.0, y: 161.5,
        size: 24.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "PWR", x: 12.0, y: 180.0,
        size: 10.0, weight: DashFontWeight.bold, color: pal.orangeDim,
        align: DashTextAlign.left, kern: 0.6
    )
    canvas.fillRect(rect: DashRect(x: 0.0, y: 158.3, width: 5.0, height: 40.9), color: withAlpha(pal.orange, 0.22))
    let ph = 40.9 * dClamp(powerFrac, 0.0, 1.0)
    if ph > 0.6 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 199.2 - ph, width: 5.0, height: ph), color: pal.orange)
    }

    // 电量整组右移，和左侧「功率」标签分栏；100 只增加一个真实数位宽，不再用魔法偏移。
    let u = 0.635
    let top = 124.2
    if hasPct {
        let shown = iClamp(pct, 0, 100)
        let wide = shown >= 100
        let shiftX = wide ? rdAdvance * u * rdFontScale : 0.0
        let valueRight = 170.0 + shiftX
        rdDrawIntGroup(
            canvas: canvas, value: shown, cells: wide ? 3 : 2, rightX: valueRight, top: top, u: u,
            bright: pal.orange, ghost: withAlpha(pal.orange, 0.16), scan: withAlpha(pal.bg, 0.26)
        )
        rdText(canvas: canvas,
            text: "%", x: valueRight + 7.5, y: 172.5,
            size: 26.0, weight: DashFontWeight.heavy, color: pal.orange,
            align: DashTextAlign.left, skew: -0.20
        )
    } else {
        rdText(canvas: canvas,
            text: "--", x: 129.4, y: 156.0,
            size: 44.0, weight: DashFontWeight.heavy, color: withAlpha(pal.orange, 0.45),
            align: DashTextAlign.right, skew: -0.20
        )
    }

    // 绿色电量格（8 段）
    let segW = 10.0
    let pitch = 12.93
    let lit = roundInt(dClamp(toDouble(pct) / 100.0, 0.0, 1.0) * 8.0)
    let on = DashPath()
    let off = DashPath()
    var i = 0
    while i < 8 {
        let r = DashRect(x: 73.0 + toDouble(i) * pitch, y: 195.8, width: segW, height: 20.0)
        if i < lit && hasPct {
            on.addRect(r)
        } else {
            off.addRect(r)
        }
        i += 1
    }
    canvas.fillPath(path: off, color: withAlpha(pal.green, 0.14))
    canvas.fillPath(path: on, color: pal.green)

    // 续航
    rdText(canvas: canvas,
        text: "續航", x: 73.0, y: 232.0,
        size: 14.0, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left
    )
    if hasRange {
        rdDrawIntGroup(
            canvas: canvas, value: roundInt(rangeKm), cells: 2, rightX: 156.0, top: 221.0, u: 0.22,
            bright: pal.white, ghost: withAlpha(pal.white, 0.14), scan: withAlpha(pal.bg, 0.24)
        )
    }
    rdText(canvas: canvas,
        text: "km", x: 160.0, y: 238.0,
        size: 11.0, weight: DashFontWeight.bold, color: pal.white,
        align: DashTextAlign.left
    )

    // 氢气 HOS
    rdText(canvas: canvas,
        text: "氫氣", x: 74.0, y: 271.0,
        size: 14.0, weight: DashFontWeight.bold, color: pal.purpleText,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "HOS", x: 112.0, y: 272.0,
        size: 10.0, weight: DashFontWeight.bold, color: withAlpha(pal.purpleText, 0.85),
        align: DashTextAlign.left, kern: 0.6
    )
    if hasNitro {
        rdText(canvas: canvas,
            text: fmt0(nitroPct) + "%", x: 195.0, y: 269.6,
            size: 19.0, weight: DashFontWeight.heavy, color: pal.purpleText,
            align: DashTextAlign.right, skew: -0.20
        )
    }
    let litN = roundInt(dClamp(nitroPct / 100.0, 0.0, 1.0) * 10.0)
    let nOn = DashPath()
    let nOff = DashPath()
    var k = 0
    while k < 10 {
        let r2 = DashRect(x: 73.8 + toDouble(k) * 11.1, y: 285.8, width: 6.6, height: 10.9)
        if k < litN && hasNitro {
            nOn.addRect(r2)
        } else {
            nOff.addRect(r2)
        }
        k += 1
    }
    canvas.fillPath(path: nOff, color: withAlpha(pal.purpleBar, 0.18))
    canvas.fillPath(path: nOn, color: pal.purpleBar)
}

// MARK: - 主车速

private func rdSpeedBlock(canvas: DashCanvas, pal: RdPalette, speed: Int) {
    rdDrawIntGroup(
        canvas: canvas, value: speed, cells: 3, rightX: 536.0, top: 110.0, u: 1.5621,
        bright: pal.white, ghost: pal.ghost, scan: withAlpha(pal.bg, 0.30)
    )
    rdText(canvas: canvas,
        text: "KM/H", x: 375.9, y: 297.3,
        size: 24.0, weight: DashFontWeight.heavy, color: pal.white,
        align: DashTextAlign.left, skew: -0.14, kern: 1.0
    )
    rdText(canvas: canvas,
        text: "時速", x: 455.0, y: 300.7,
        size: 14.0, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left
    )
}

// MARK: - 档位六边形

private func rdGearBlock(
    canvas: DashCanvas,
    lay: RdLayout,
    pal: RdPalette,
    label: String,
    gear: RdGear,
    pulse: Double
) {
    let cx = lay.gearCx
    let cy = lay.gearCy
    let r = lay.gearR * (1.0 + 0.06 * pulse)
    let outer = rdHexagonPath(cx: cx, cy: cy, r: r)
    let inner = rdHexagonPath(cx: cx, cy: cy, r: r - 10.8)
    canvas.strokePath(path: outer, color: gear.primary, lineWidth: 2.6, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    canvas.strokePath(path: inner, color: withAlpha(gear.primary, 0.72), lineWidth: 3.2, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)

    // 档位字符：窄体斜切 + 扫描线
    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: 0.66, sy: 1.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let size = strLen(label) > 1 ? 58.0 : 76.0
    rdText(canvas: canvas,
        text: label, x: 0.0, y: 0.0,
        size: size, weight: DashFontWeight.heavy, color: gear.primary,
        align: DashTextAlign.center, skew: -0.18
    )
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.restore()
    let halfW = strLen(label) > 1 ? 34.0 : 20.0
    rdScanlines(canvas: canvas, x: cx - halfW, y: cy - 30.0, w: halfW * 2.0, h: 60.0, color: withAlpha(pal.bg, 0.30), period: 2.8, thick: 1.3)

    // 中英文上下两行居中，避免 1.15 倍后在同一行首尾相撞。
    rdText(canvas: canvas,
        text: gear.chineseTag, x: cx, y: lay.gearLabelY - 2.0,
        size: 15.0, weight: DashFontWeight.bold, color: gear.primary,
        align: DashTextAlign.center
    )
    rdText(canvas: canvas,
        text: gear.englishTag, x: cx, y: lay.gearLabelY + 16.0,
        size: 10.0, weight: DashFontWeight.bold, color: withAlpha(gear.primary, 0.85),
        align: DashTextAlign.center, kern: 0.6
    )
}

// MARK: - 输出块

func rdHasPowerSource(s: TelemetrySnapshot) -> Bool {
    return s.bleConnected || s.telemetrySource == TelemetrySource.vehicleBLE || s.telemetrySource == TelemetrySource.externalController || s.peakPowerWatts > 0.0 || s.peakRegenWatts < 0.0
}

private func rdOutputBlock(canvas: DashCanvas, lay: RdLayout, pal: RdPalette, kw: Double, hasPower: Bool, peakKw: Double) {
    rdText(canvas: canvas,
        text: "輸出", x: lay.outLabelX, y: 240.4,
        size: 14.0, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "OUTPUT", x: lay.outLabelX + 38.0, y: 241.0,
        size: 10.0, weight: DashFontWeight.bold, color: pal.orangeDim,
        align: DashTextAlign.left, kern: 0.6
    )
    let u = 0.451
    let top = 254.2
    let v = dAbs(kw)
    let whole = floorInt(v)
    let frac = iClamp(roundInt((v - toDouble(whole)) * 10.0), 0, 9)
    // 回收为负值：显示负数，不吞符号。
    let negative = kw < 0.0 && (whole > 0 || frac > 0)
    if hasPower {
        rdDrawDecimal(canvas: canvas, whole: whole, frac: frac, rightX: lay.outRightX, top: top, u: u, color: pal.white, negative: negative)
    } else {
        rdText(canvas: canvas,
            text: "--.-", x: lay.outRightX, y: 277.0,
            size: 34.0, weight: DashFontWeight.heavy, color: withAlpha(pal.white, 0.40),
            align: DashTextAlign.right, skew: -0.20
        )
    }
    rdText(canvas: canvas,
        text: "kW", x: lay.outRightX + 4.2, y: 286.6,
        size: 16.0, weight: DashFontWeight.heavy, color: pal.white,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "峰值", x: lay.outLabelX, y: 315.0,
        size: 11.0, weight: DashFontWeight.bold, color: pal.orangeDim,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: fmt1(dAbs(peakKw)) + " kW", x: lay.outLabelX + 34.0, y: 315.0,
        size: 11.0, weight: DashFontWeight.bold, color: pal.white,
        align: DashTextAlign.left
    )
}

// MARK: - 右侧量程条

private func rdRangeBar(canvas: DashCanvas, lay: RdLayout, pal: RdPalette, outFrac: Double, regenFrac: Double) {
    let x0 = lay.rangeX0
    let x1 = lay.rangeX0 + 25.0
    let xg = lay.rangeX1
    let y0 = lay.rangeY0
    let y1 = lay.rangeY1
    let zeroY = y0 + (y1 - y0) * 0.78

    // 柱体：零点以上（输出段）略亮，零点以下（回收段）略暗
    canvas.fillRect(rect: DashRect(x: x0, y: y0, width: x1 - x0, height: zeroY - y0), color: withAlpha(pal.white, 0.10))
    canvas.fillRect(rect: DashRect(x: x0, y: zeroY, width: x1 - x0, height: y1 - zeroY), color: withAlpha(pal.white, 0.06))
    // 右侧暗槽与两侧边线
    canvas.fillRect(rect: DashRect(x: x1, y: y0, width: xg - x1 - 1.0, height: y1 - y0), color: withAlpha(pal.white, 0.035))
    canvas.fillRect(rect: DashRect(x: x0, y: y0, width: 1.0, height: y1 - y0), color: withAlpha(pal.white, 0.28))
    canvas.fillRect(rect: DashRect(x: xg, y: y0, width: 1.0, height: y1 - y0), color: withAlpha(pal.white, 0.25))

    // 横向分段缝（实测节距 12.7）
    let gaps = DashPath()
    var yy = y0 + 12.7
    while yy < y1 {
        gaps.addRect(DashRect(x: x0, y: yy, width: x1 - x0, height: 2.4))
        yy += 12.7
    }
    canvas.fillPath(path: gaps, color: withAlpha(pal.bg, 0.85))

    // 输出 / 回收填充
    let up = dClamp(outFrac, 0.0, 1.0)
    if up > 0.004 {
        let topY = zeroY - (zeroY - y0) * up
        let hot = mixColor(pal.orange, pal.red, dClamp(up * 1.15 - 0.15, 0.0, 1.0))
        canvas.fillRect(rect: DashRect(x: x0 + 1.0, y: topY, width: x1 - x0 - 2.0, height: zeroY - topY), color: hot)
    }
    let down = dClamp(regenFrac, 0.0, 1.0)
    if down > 0.004 {
        let botY = zeroY + (y1 - zeroY) * down
        canvas.fillRect(rect: DashRect(x: x0 + 1.0, y: zeroY, width: x1 - x0 - 2.0, height: botY - zeroY), color: pal.green)
    }

    // 柱体上的两枚装饰六边形（实测中心 (793,176) / (792.5,244)，R≈24.8）
    let span = y1 - y0
    let deco1 = rdHexagonPath(cx: x0 + 17.0, cy: y0 + span * 0.38, r: 24.8)
    let deco2 = rdHexagonPath(cx: x0 + 16.5, cy: y0 + span * 0.56, r: 24.8)
    canvas.strokePath(path: deco1, color: withAlpha(pal.white, 0.30), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    canvas.strokePath(path: deco2, color: withAlpha(pal.white, 0.30), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)

    // 标签（实测位于柱体右侧）
    rdText(canvas: canvas,
        text: "MAX", x: xg + 3.0, y: y0 + 12.0,
        size: 11.0, weight: DashFontWeight.heavy, color: pal.red,
        align: DashTextAlign.center, kern: 0.8
    )
    rdText(canvas: canvas,
        text: "0", x: xg - 3.5, y: zeroY,
        size: 13.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.center
    )
    rdText(canvas: canvas,
        text: "回收", x: xg + 3.0, y: y1 - 19.0,
        size: 11.0, weight: DashFontWeight.heavy, color: pal.green,
        align: DashTextAlign.center
    )
}

// MARK: - 底栏（胎压 / 同步曲线 / 里程）

private func rdTireCell(
    canvas: DashCanvas,
    pal: RdPalette,
    x: Double,
    tag: String,
    bar: Double,
    tempC: Double,
    hasData: Bool
) {
    let box = DashRect(x: x, y: 426.7, width: 19.0, height: 38.3)
    canvas.strokePath(
        path: rdRectPath(rect: box), color: withAlpha(pal.orange, 0.85),
        lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil
    )
    rdText(canvas: canvas,
        text: tag, x: x + 9.5, y: 445.8,
        size: 15.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.center
    )
    if hasData {
        let v = dAbs(bar)
        rdText(canvas: canvas,
            text: fmt1(v), x: x + 61.0, y: 439.0,
            size: 17.0, weight: DashFontWeight.heavy, color: pal.white,
            align: DashTextAlign.right, monoDigits: true, skew: -0.20
        )
        rdText(canvas: canvas,
            text: fmt0(tempC) + "°C", x: x + 25.0, y: 458.0,
            size: 11.0, weight: DashFontWeight.bold, color: pal.orangeDim,
            align: DashTextAlign.left
        )
    } else {
        rdText(canvas: canvas,
            text: "--.-", x: x + 61.0, y: 437.0,
            size: 17.0, weight: DashFontWeight.heavy, color: withAlpha(pal.white, 0.38),
            align: DashTextAlign.right, skew: -0.20
        )
    }
}

private func rdRectPath(rect: DashRect) -> DashPath {
    let p = DashPath()
    p.addRect(rect)
    return p
}

private func rdBottomRow(
    canvas: DashCanvas,
    pal: RdPalette,
    frontBar: Double,
    frontTemp: Double,
    rearBar: Double,
    rearTemp: Double,
    hasTires: Bool,
    history: [Double],
    tripKm: Double
) {
    rdTireCell(canvas: canvas, pal: pal, x: 19.9, tag: "前", bar: frontBar, tempC: frontTemp, hasData: hasTires)
    rdTireCell(canvas: canvas, pal: pal, x: 149.4, tag: "後", bar: rearBar, tempC: rearTemp, hasData: hasTires)

    // 同步曲线框
    let box = DashRect(x: 306.0, y: 423.0, width: 234.0, height: 46.0)
    canvas.fillRect(rect: box, color: rgba(20.0, 9.0, 30.0, 0.55))
    canvas.strokePath(
        path: rdRectPath(rect: box), color: withAlpha(pal.orange, 0.62),
        lineWidth: 1.2, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil
    )
    rdText(canvas: canvas,
        text: "SYNC", x: 312.0, y: 432.0,
        size: 8.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.left, kern: 0.8
    )
    let n = history.count
    if n >= 2 {
        let peak = dMax(1.0, listMaxDouble(history, 1.0))
        let cx0 = 322.8
        let cx1 = 528.6
        let cyTop = 430.0
        let cyBot = 450.0
        let curve = DashPath()
        let smooth = DashPath()
        var i = 0
        var acc = 0.0
        while i < n {
            let t = toDouble(i) / toDouble(n - 1)
            let x = cx0 + (cx1 - cx0) * t
            let frac = dClamp(history[i] / peak, 0.0, 1.0)
            let y = cyBot - (cyBot - cyTop) * frac
            if i == 0 {
                curve.moveTo(x, y)
            } else {
                curve.lineTo(x, y)
            }
            acc = acc * 0.72 + frac * 0.28
            let ys = cyBot - (cyBot - cyTop) * dClamp(acc, 0.0, 1.0) + 6.0
            if i == 0 {
                smooth.moveTo(x, ys)
            } else {
                smooth.lineTo(x, ys)
            }
            i += 1
        }
        canvas.strokePath(path: curve, color: pal.orange, lineWidth: 1.6, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
        canvas.strokePath(path: smooth, color: pal.green, lineWidth: 1.6, cap: DashLineCap.round, join: DashLineJoin.round, dash: nil)
    }
    canvas.fillRect(rect: DashRect(x: 429.8, y: 424.0, width: 1.4, height: 44.0), color: withAlpha(pal.white, 0.55))

    // 里程（无总里程数据源，显示本次行程）
    rdText(canvas: canvas,
        text: "TRIP", x: 690.0, y: 440.0,
        size: 11.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.left, kern: 0.8
    )
    rdDrawIntGroup(
        canvas: canvas, value: roundInt(tripKm), cells: 5, rightX: 807.3, top: 431.7, u: 0.234,
        bright: pal.white, ghost: withAlpha(pal.white, 0.12), scan: withAlpha(pal.bg, 0.24)
    )
    rdText(canvas: canvas,
        text: "km", x: 812.0, y: 446.0,
        size: 11.0, weight: DashFontWeight.bold, color: pal.white,
        align: DashTextAlign.left
    )
}

// MARK: - 同步率条

private func rdSyncOverlay(canvas: DashCanvas, pal: RdPalette, pct: Double, releasing: Bool) {
    canvas.fillRect(rect: DashRect(x: 0.0, y: 327.5, width: 848.0, height: 0.9), color: withAlpha(pal.green, 0.55))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 395.8, width: 848.0, height: 1.7), color: withAlpha(pal.green, 0.55))
    rdText(canvas: canvas,
        text: releasing ? "同步解除" : "同步率", x: 165.9, y: 359.5,
        size: 26.0, weight: DashFontWeight.heavy, color: pal.green,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: releasing ? "SYNC RELEASE" : "SYNC RATIO", x: 165.9, y: 337.0,
        size: 10.0, weight: DashFontWeight.bold, color: withAlpha(pal.green, 0.80),
        align: DashTextAlign.left, kern: 0.8
    )
    let v = dClamp(pct, 0.0, 100.0)
    let whole = floorInt(v)
    let frac = iClamp(roundInt((v - toDouble(whole)) * 10.0), 0, 9)
    rdDrawDecimal(canvas: canvas, whole: whole, frac: frac, rightX: 400.0, top: 343.3, u: 0.325, color: pal.white)
    rdText(canvas: canvas,
        text: "%", x: 406.0, y: 359.5,
        size: 20.0, weight: DashFontWeight.heavy, color: pal.white,
        align: DashTextAlign.left, skew: -0.20
    )
    let track = DashRect(x: 519.4, y: 358.3, width: 257.2, height: 8.4)
    canvas.fillRect(rect: track, color: withAlpha(pal.green, 0.16))
    canvas.fillRect(rect: DashRect(x: track.minX, y: track.minY, width: track.width * dClamp(v / 100.0, 0.0, 1.0), height: track.height), color: pal.green)
}

// MARK: - 驻车覆盖层

private func rdParkOverlay(canvas: DashCanvas, pal: RdPalette, gx0: Double, gy0: Double, gw: Double, gh: Double) {
    canvas.fillRect(rect: DashRect(x: gx0, y: gy0, width: gw, height: gh), color: rgba(8.0, 3.0, 14.0, 0.58))

    // 顶部「駐車 PARK」标签
    let tag = DashRect(x: 363.0, y: 50.0, width: 116.0, height: 25.0)
    canvas.fillRect(rect: tag, color: rgba(18.0, 8.0, 28.0, 0.92))
    canvas.strokePath(path: rdRectPath(rect: tag), color: pal.orange, lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    rdText(canvas: canvas,
        text: "駐車", x: 390.0, y: 62.5,
        size: 15.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.center
    )
    rdText(canvas: canvas,
        text: "PARK", x: 446.0, y: 63.0,
        size: 12.0, weight: DashFontWeight.heavy, color: pal.white,
        align: DashTextAlign.center, kern: 1.2
    )

    // 两侧斜纹翼
    rdHazardBand(canvas: canvas, x: 130.0, y: 158.3, w: 120.0, h: 60.0, color: pal.orange, period: 22.4, stripe: 10.7)
    rdHazardBand(canvas: canvas, x: 621.0, y: 158.3, w: 120.0, h: 60.0, color: pal.orange, period: 22.4, stripe: 10.7)

    // 中央横幅
    let banner = DashRect(x: 252.2, y: 150.8, width: 366.8, height: 94.2)
    canvas.fillRect(rect: banner, color: rgba(16.0, 7.0, 26.0, 0.94))
    canvas.strokePath(path: rdRectPath(rect: banner), color: pal.orange, lineWidth: 2.0, cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil)
    rdText(canvas: canvas,
        text: "駐車中", x: 435.6, y: 189.0,
        size: 40.0, weight: DashFontWeight.heavy, color: pal.orange,
        align: DashTextAlign.center, kern: 4.0
    )
    rdText(canvas: canvas,
        text: "PARKED", x: 435.6, y: 226.0,
        size: 13.0, weight: DashFontWeight.heavy, color: pal.white,
        align: DashTextAlign.center, kern: 3.0
    )
}

// MARK: - 警告 / 超载全屏场景

private func rdAlertScene(
    canvas: DashCanvas,
    lay: RdLayout,
    pal: RdPalette,
    speed: Int,
    now: Double,
    gx0: Double,
    gy0: Double,
    gw: Double,
    gh: Double
) {
    let bg = rgba(47.0, 1.0, 12.0)
    let line = rgba(255.0, 84.0, 84.0, 0.14)
    let fill = rgba(255.0, 84.0, 84.0, 0.11)
    canvas.fillRect(rect: DashRect(x: gx0, y: gy0, width: gw, height: gh), color: withAlpha(bg, 0.66))
    canvas.save()
    canvas.translate(dx: gx0, dy: gy0)
    rdHexGrid(canvas: canvas, w: gw, h: gh, line: line, accent: fill, accentFill: withAlpha(pal.orange, 0.06))
    canvas.restore()

    let bandText = rgba(207.0, 158.0, 46.0)
    let rowA = "警告  暴走  功率極限  "
    let rowB = "功率極限  暴走  警告  "

    // 顶部警示带
    let topY = lay.alertTopY
    let topH = lay.alertTopH
    canvas.fillRect(rect: DashRect(x: gx0, y: topY, width: gw, height: topH), color: rgba(0.0, 0.0, 0.0, 0.34))
    rdHazardBand(canvas: canvas, x: gx0, y: topY, w: gw, h: 9.0, color: withAlpha(pal.orange, 0.55), period: 22.4, stripe: 10.7)
    rdHazardBand(canvas: canvas, x: gx0, y: topY + topH - 9.0, w: gw, h: 9.0, color: withAlpha(pal.orange, 0.55), period: 22.4, stripe: 10.7)
    let rowSize = dMax(16.0, (topH - 22.0) * 0.42)
    let periodA = toDouble(strLen(rowA)) * rowSize * 0.92 * rdFontScale
    let periodB = toDouble(strLen(rowB)) * rowSize * 0.92 * rdFontScale
    let offA = dRem(dAbs(now) * 46.0, dMax(60.0, periodA))
    let offB = dRem(dAbs(now) * 38.0, dMax(60.0, periodB))
    rdText(canvas: canvas,
        text: rowA + rowA + rowA, x: -offA, y: topY + 9.0 + rowSize * 0.62,
        size: rowSize, weight: DashFontWeight.heavy, color: bandText,
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: rowB + rowB + rowB, x: -periodB + offB, y: topY + topH - 9.0 - rowSize * 0.62,
        size: rowSize, weight: DashFontWeight.heavy, color: bandText,
        align: DashTextAlign.left
    )

    // 底部警示带（压缩到底栏上方，避免遮住胎压与同步率读数）
    let botY = 380.0
    let botH = 24.0
    canvas.fillRect(rect: DashRect(x: gx0, y: botY, width: gw, height: botH), color: rgba(0.0, 0.0, 0.0, 0.34))
    rdHazardBand(canvas: canvas, x: gx0, y: botY, w: gw, h: 9.0, color: withAlpha(pal.orange, 0.55), period: 22.4, stripe: 10.7)
    rdHazardBand(canvas: canvas, x: gx0, y: botY + botH - 9.0, w: gw, h: 9.0, color: withAlpha(pal.orange, 0.55), period: 22.4, stripe: 10.7)
    let bSize = 15.0
    let periodC = toDouble(strLen(rowA)) * bSize * 0.92 * rdFontScale
    let offC = dRem(dAbs(now) * 52.0, dMax(60.0, periodC))
    rdText(canvas: canvas,
        text: rowA + rowA + rowA, x: -offC, y: botY + 9.0 + bSize * 0.66,
        size: bSize, weight: DashFontWeight.heavy, color: bandText,
        align: DashTextAlign.left
    )

    // 巨型车速
    rdDrawIntGroup(
        canvas: canvas, value: speed, cells: 3, rightX: 592.4, top: 111.7, u: 2.331,
        bright: pal.white, ghost: mixColor(bg, pal.white, 0.10), scan: withAlpha(bg, 0.30)
    )
    // 放大后的单位移到巨型车速右侧独立成两行，避免夹在数字与底部警戒带之间。
    rdText(canvas: canvas,
        text: "KM/H", x: 620.0, y: 320.0,
        size: 32.0, weight: DashFontWeight.heavy, color: pal.white,
        align: DashTextAlign.left, skew: -0.14, kern: 1.2
    )
    rdText(canvas: canvas,
        text: "時速", x: 620.0, y: 356.0,
        size: 18.0, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left
    )
}

// MARK: - 主题私有状态（同步率动画）

private final class RdState {
    var started: Bool = false
    var syncStart: Double = 0.0
    var syncMode: Int = 0
    var wasConnected: Bool = false
    var lastStamp: Double = -1.0
    var lastScreenId: String = ""
    var hasBootedOnce: Bool = false
    var bootActive: Bool = false
    var bootElapsed: Double = 99.0
    var lastMainPowerOn: Bool = true
    var hexPhase: Double = 0.0
    var hexRegenMix: Double = 0.0
    var hexOutputMix: Double = 0.0
}

private let rdState = RdState()

// MARK: - 入口

public func drawRideDashTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "ridedash",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let pal = rdPalette()
    let tpal = rdThemePalette()
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let sp = ctx.screen
    let ws = dMax(0.25, sp.width / 848.0)
    let hs = dMax(0.25, sp.height / 480.0)
    let uni = dMin(ws, hs)
    let offX = (sp.width - 848.0 * uni) * 0.5
    let offY = (sp.height - 480.0 * uni) * 0.5
    let gx0 = -offX / uni
    let gy0 = -offY / uni
    let gw = sp.width / uni
    let gh = sp.height / uni
    let lay = rdLayout(sp: sp, uni: uni, offX: offX, offY: offY)
    let now = ctx.now

    var powerOn = true
    if let v = s.vehicleMainPowerOn {
        powerOn = v
    }

    // 同步率动画：连接建立后爬升到 100%，断开时回落
    let connected = s.bleConnected
    // 冷启动 / 停更超过 2s / 时间回拨：清空上一段连接的同步率残留，保证单帧渲染可复现。
    if rdState.lastStamp < 0.0 || dAbs(now - rdState.lastStamp) > 2.0 {
        rdState.started = false
        rdState.syncMode = 0
    }
    if !rdState.started {
        rdState.started = true
        rdState.syncStart = now
        rdState.syncMode = 1
        rdState.wasConnected = connected
    }
    if connected && !rdState.wasConnected {
        rdState.syncStart = now
        rdState.syncMode = 1
    }
    if !connected && rdState.wasConnected {
        rdState.syncStart = now
        rdState.syncMode = 2
    }
    rdState.wasConnected = connected
    let syncElapsed = dMax(0.0, now - rdState.syncStart)
    var syncPct = 0.0
    var syncShow = false
    var syncRelease = false
    if rdState.syncMode == 1 {
        let p = dClamp(syncElapsed / 2.2, 0.0, 1.0)
        syncPct = dLerp(91.4, 100.0, p)
        syncShow = syncElapsed < 6.0
        if syncElapsed >= 6.0 {
            rdState.syncMode = 0
        }
    } else if rdState.syncMode == 2 {
        let p = dClamp(syncElapsed / 1.6, 0.0, 1.0)
        syncPct = dLerp(6.3, 0.0, p)
        syncShow = syncElapsed < 3.0
        syncRelease = true
        if syncElapsed >= 3.0 {
            rdState.syncMode = 0
        }
    }

    let speedInt = iMax(0, roundInt(s.speedKmh))
    let warn = ctx.fx.loadOutFrac >= 0.96 || ctx.fx.speedFrac >= 0.96
    var gearParked = false
    if ctx.effectiveGear.hasData {
        let gl = ctx.effectiveGear.label
        gearParked = gl == "P" || gl == "p" || gl == "PARK" || gl == "Park" || gl == "park"
    }
    let parked = !powerOn || gearParked
    let powerMoving = dAbs(s.speedKmh) >= 0.3 && !parked
    // 常态底色持续跟随当前档位，而不是仅在换挡闪烁时使用档位色。
    var hexGearColor = pal.purple
    if ctx.effectiveGear.hasData {
        hexGearColor = rdResolveGear(label: ctx.effectiveGear.label).primary
    }
    if parked {
        hexGearColor = rgba(232.0, 228.0, 220.0)
    }
    let regenTarget = powerMoving ? dClamp(ctx.fx.loadRegenFrac * 1.35, 0.0, 1.0) : 0.0
    // 加速涟漪：只要在输出就给出可见下限，整体仍明显弱于回收波。
    var outputTarget = 0.0
    if powerMoving {
        let outFrac = dClamp(ctx.fx.loadOutFrac, 0.0, 1.0)
        if outFrac > 0.02 {
            outputTarget = dClamp(0.22 + outFrac * 0.26, 0.0, 0.48)
        }
    }
    if ctx.fx.didSnap {
        rdState.hexRegenMix = regenTarget
        rdState.hexOutputMix = outputTarget
    } else {
        rdState.hexRegenMix = reactiveExpEase(rdState.hexRegenMix, regenTarget, ctx.fx.dt, regenTarget > rdState.hexRegenMix ? 0.10 : 0.20)
        rdState.hexOutputMix = reactiveExpEase(rdState.hexOutputMix, outputTarget, ctx.fx.dt, outputTarget > rdState.hexOutputMix ? 0.12 : 0.22)
    }
    rdState.hexPhase = dRem(rdState.hexPhase + ctx.fx.dt * (0.46 + 0.72 * dMax(rdState.hexRegenMix, rdState.hexOutputMix)), 10000.0)

    // 开机自检状态机：投送建立（dashboardConnected 由 false→true）或整车电源 OFF→ON 时播放。
    // 静态单帧快照 / 画廊预览 / 屏幕切换走冷启动分支，不触发开机动效。
    let rawDt = rdState.lastStamp > 0.0 ? (now - rdState.lastStamp) : -1.0
    let screenChanged = rdState.lastScreenId != ctx.screen.id
    let isColdStart = screenChanged || rdState.lastStamp < 0.0 || rawDt < 0.0
    let isLongGap = !isColdStart && rawDt > 2.0
    let dt = (isColdStart || isLongGap) ? 0.0 : rawDt
    rdState.lastStamp = now
    rdState.lastScreenId = ctx.screen.id

    if isColdStart {
        rdState.hasBootedOnce = false
        rdState.bootActive = false
        rdState.bootElapsed = 99.0
    } else if !s.dashboardConnected {
        rdState.hasBootedOnce = false
        rdState.bootActive = false
        rdState.bootElapsed = 99.0
    } else if !isLongGap {
        let powerWokeUp = !rdState.lastMainPowerOn && powerOn
        if !rdState.hasBootedOnce {
            rdState.hasBootedOnce = true
            if s.isSimulated || s.speedKmh < 8.0 {
                rdState.bootActive = true
                rdState.bootElapsed = 0.0
            }
        } else if powerWokeUp {
            rdState.bootActive = true
            rdState.bootElapsed = 0.0
        }
    }
    rdState.lastMainPowerOn = powerOn
    if rdState.bootActive {
        rdState.bootElapsed = rdState.bootElapsed + dt
        if rdState.bootElapsed >= 3.15 {
            rdState.bootActive = false
            rdState.bootElapsed = 99.0
        }
    }

    // 背景（不受遮挡裁剪影响）
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height), color: pal.bg)

    canvas.save()
    canvas.clipOutKeepouts()
    canvas.translate(dx: offX, dy: offY)
    canvas.scale(sx: uni, sy: uni)

    if rdState.bootActive {
        rdBootPage(
            canvas: canvas, pal: pal, elapsed: rdState.bootElapsed,
            gx0: gx0, gy0: gy0, gw: gw, gh: gh, shiftX: lay.bootShiftX
        )
    } else {
        canvas.save()
        canvas.translate(dx: gx0, dy: gy0)
        rdHexGrid(canvas: canvas, w: gw, h: gh, line: withAlpha(hexGearColor, 0.09), accent: withAlpha(pal.hexFill, 0.0), accentFill: withAlpha(pal.hexAccentFill, 0.0))
        // 常态底网格与持续流动波始终跟随当前档位；换挡波只是额外的一次闪烁。
        rdHexWave(canvas: canvas, w: gw, h: gh, phase: rdState.hexPhase * 0.62 + 0.37, strength: 0.42, band: 0.34, color: hexGearColor)
        // 输出：橙色涟漪向外扩散（克制）；回收：绿色蜂巢从外圈向内收拢；换挡：新档位颜色快速扩散。
        rdHexWave(canvas: canvas, w: gw, h: gh, phase: rdState.hexPhase, strength: rdState.hexOutputMix, band: 0.22, color: pal.orange)
        rdHexWave(canvas: canvas, w: gw, h: gh, phase: rdState.hexPhase + 0.18, strength: rdState.hexRegenMix, band: 0.34, color: pal.green, inward: true)
        let hexShiftT = ctx.fx.gearShiftElapsedSec
        if hexShiftT >= 0.0 && hexShiftT < 0.95 && strLen(ctx.fx.activeGearLabel) > 0 {
            let shiftGear = rdResolveGear(label: ctx.fx.activeGearLabel)
            let shiftStrength = dClamp(1.0 - hexShiftT / 0.95, 0.0, 1.0) * 0.95
            rdHexWave(canvas: canvas, w: gw, h: gh, phase: 0.08 + hexShiftT * 1.85, strength: shiftStrength, band: 0.34, color: shiftGear.primary)
        }
        canvas.restore()
        canvas.fillRect(rect: DashRect(x: gx0, y: lay.bandTopY, width: gw, height: 1.7), color: withAlpha(pal.orange, 0.45))
        rdHazardBand(canvas: canvas, x: gx0, y: lay.bandTopY + 3.2, w: gw, h: 13.0, color: pal.band, period: 22.4, stripe: 10.7)
        rdHazardBand(canvas: canvas, x: gx0, y: 405.0, w: gw, h: 7.5, color: pal.band, period: 22.4, stripe: 10.7)

        // 状态行
        var signalLevel = 0
        if s.hasGPSFix {
            signalLevel = iClamp(4 - roundInt(s.gpsAccuracyMeters / 12.0), 1, 4)
        }
        var tempText = "--°C"
        if let t = s.weather.temperatureC {
            tempText = fmt0(t) + "°C"
        }
        rdStatusRow(
            canvas: canvas, lay: lay, pal: pal,
            clock: snapshotClockText(s), tempText: tempText,
            ready: powerOn && s.bleConnected, signalLevel: signalLevel, bleOn: s.bleConnected
        )

        // 左侧电量块
        var pct = 0
        var hasPct = false
        if let p = ctx.battery.percent {
            pct = p
            hasPct = true
        }
        var rangeKm = 0.0
        var hasRange = false
        if let r = s.vehicleRangeKm {
            rangeKm = r
            hasRange = true
        }
        var voltText = ""
        if let vt = resolveBatteryPresentation(s: s).voltageText {
            voltText = vt
        }
        rdLeftBlock(
            canvas: canvas, pal: pal,
            pct: pct, hasPct: hasPct,
            voltText: voltText,
            rangeKm: rangeKm, hasRange: hasRange,
            nitroPct: s.nitro.levelPercent, hasNitro: s.nitro.hasTank,
            powerFrac: ctx.fx.loadOutFrac
        )

        // 主车速
        rdSpeedBlock(canvas: canvas, pal: pal, speed: speedInt)

        // 档位六边形
        var gearLabel = ""
        if ctx.effectiveGear.hasData {
            gearLabel = ctx.effectiveGear.label
        }
        var gear = rdResolveGear(label: gearLabel)
        if parked {
            gear = RdGear(key: "P", englishTag: "PARK", chineseTag: "驻车", primary: rgba(232.0, 228.0, 220.0), secondary: rgba(160.0, 156.0, 150.0))
            gearLabel = "P"
        }
        rdGearBlock(canvas: canvas, lay: lay, pal: pal, label: gearLabel, gear: gear, pulse: ctx.fx.gearShiftPulse)

        // 输出块
        var kw = 0.0
        // 已接入车辆 / 控制器时，功率包暂时超时应显示 0.0，而不是误认为从未有过功率源。
        var hasPower = rdHasPowerSource(s: s)
        if let w = s.vehiclePowerWatts {
            // 部分控制器停车后仍回报最后一次功率；静止时电机输出与回收都按 0 显示。
            kw = powerMoving ? w / 1000.0 : 0.0
            hasPower = true
        }
        rdOutputBlock(canvas: canvas, lay: lay, pal: pal, kw: kw, hasPower: hasPower, peakKw: s.peakPowerWatts / 1000.0)

        // 量程条与读数共用同一清零条件，避免停车后仍停留在最后的输出 / 回收值。
        rdRangeBar(
            canvas: canvas, lay: lay, pal: pal,
            outFrac: powerMoving ? ctx.fx.loadOutFrac : 0.0,
            regenFrac: powerMoving ? ctx.fx.loadRegenFrac : 0.0
        )

        // 底栏
        var frontBar = 0.0
        var frontTemp = 0.0
        var rearBar = 0.0
        var rearTemp = 0.0
        if let v = ctx.effectiveTires.frontPressureBar {
            frontBar = v
        }
        if let v = ctx.effectiveTires.frontTemperatureC {
            frontTemp = v
        }
        if let v = ctx.effectiveTires.rearPressureBar {
            rearBar = v
        }
        if let v = ctx.effectiveTires.rearTemperatureC {
            rearTemp = v
        }
        rdBottomRow(
            canvas: canvas, pal: pal,
            frontBar: frontBar,
            frontTemp: frontTemp,
            rearBar: rearBar,
            rearTemp: rearTemp,
            hasTires: ctx.effectiveTires.hasSamples,
            history: s.speedHistory,
            tripKm: s.tripDistanceKm
        )

        if syncShow {
            rdSyncOverlay(canvas: canvas, pal: pal, pct: syncPct, releasing: syncRelease)
        }
        if parked {
            rdParkOverlay(canvas: canvas, pal: pal, gx0: gx0, gy0: gy0, gw: gw, gh: gh)
        }
    }

    // 功率 / 速度警告：在主界面之上叠加，实时读数保持可读（超载整屏由 nitroEntry 接管）
    if warn {
        rdAlertScene(canvas: canvas, lay: lay, pal: pal, speed: speedInt, now: now, gx0: gx0, gy0: gy0, gw: gw, gh: gh)
    }

    // 换挡瞬间整屏档位色染色（跟随引擎 gearShiftPulse 衰减）
    if !rdState.bootActive && ctx.fx.gearShiftPulse > 0.01 && strLen(ctx.fx.activeGearLabel) > 0 {
        let tintGear = rdResolveGear(label: ctx.fx.activeGearLabel)
        canvas.fillRect(
            rect: DashRect(x: gx0, y: gy0, width: gw, height: gh),
            color: withAlpha(tintGear.primary, 0.07 * dClamp(ctx.fx.gearShiftPulse, 0.0, 1.0))
        )
    }

    // 换挡横幅：走引擎换挡总线（档位变化时 gearShiftElapsedSec 归零）
    let shiftT = ctx.fx.gearShiftElapsedSec
    if !rdState.bootActive && ctx.fx.gearMix > 0.05 && strLen(ctx.fx.activeGearLabel) > 0 && shiftT >= 0.0 && shiftT < 0.95 {
        var fromLbl = ctx.fx.previousGearLabel
        if strLen(fromLbl) == 0 {
            fromLbl = ctx.fx.activeGearLabel
        }
        let fromGear = rdResolveGear(label: fromLbl)
        let toGear = rdResolveGear(label: ctx.fx.activeGearLabel)
        rdShiftBanner(
            canvas: canvas, pal: pal, x0: lay.bannerX0, t: shiftT,
            fromKey: fromGear.key, toKey: toGear.key,
            up: ctx.fx.gearShiftDirection >= 0, accent: toGear.primary
        )
    }

    // 导航视口（未导航时自动收缩为 0 像素），同样受遮挡裁剪约束；开机自检期间整屏占用，不叠加
    if !rdState.bootActive {
        drawNavViewportWidget(
            canvas: canvas,
            slot: stage.navSlot,
            slideOffsetX: stage.navSlideOffsetX,
            ctx: ctx,
            pal: tpal,
            frameStyle: NavFrameStyle.seamlessVignette
        )
    }

    canvas.restore()
}



// MARK: - 换挡横幅（GEAR SHIFT 动效）
//
// 1:1 复刻原型视频的换挡页：顶部档位色条（黑字「換檔 GEAR UP — 01 → 02」+ 右侧 45° 斜纹）、
// 左下巨型档位字符 + 中文档位名 + 「MODE · DRIVE」、右侧舊檔 / 新檔 / 同步 三行与进度条、
// 底部档位色细线。触发与计时完全走引擎换挡总线（ctx.fx.gearShiftElapsedSec /
// previousGearLabel / activeGearLabel / gearShiftDirection），不额外维护私有状态。

private func rdShiftIndex(key: String) -> Int {
    if key == "A" {
        return 0
    }
    if key == "E" {
        return 1
    }
    if key == "D" {
        return 2
    }
    if key == "S" {
        return 3
    }
    if key == "4" {
        return 4
    }
    if key == "X1" {
        return 5
    }
    if key == "X2" {
        return 6
    }
    return -1
}

private func rdShiftTag(key: String) -> String {
    let i = rdShiftIndex(key: key)
    if i < 0 {
        return key
    }
    if i < 10 {
        return "0" + fmt0(toDouble(i))
    }
    return fmt0(toDouble(i))
}

private func rdShiftName(key: String) -> String {
    if key == "A" {
        return "助力"
    }
    if key == "E" {
        return "節能"
    }
    if key == "D" {
        return "標準"
    }
    if key == "S" {
        return "運動"
    }
    if key == "4" {
        return "極速"
    }
    if key == "X1" {
        return "自訂一"
    }
    if key == "X2" {
        return "自訂二"
    }
    if key == "R" {
        return "倒車"
    }
    if key == "N" {
        return "空檔"
    }
    if key == "P" {
        return "駐車"
    }
    return "檔位"
}

private func rdShiftMode(key: String) -> String {
    if key == "A" {
        return "ASSIST"
    }
    if key == "E" {
        return "ECO"
    }
    if key == "D" {
        return "DRIVE"
    }
    if key == "S" {
        return "SPORT"
    }
    if key == "4" {
        return "FULL"
    }
    if key == "X1" {
        return "CUSTOM X1"
    }
    if key == "X2" {
        return "CUSTOM X2"
    }
    if key == "R" {
        return "REVERSE"
    }
    if key == "N" {
        return "NEUTRAL"
    }
    if key == "P" {
        return "PARK"
    }
    return "GEAR"
}

private func rdShiftStripes(
    canvas: DashCanvas,
    x: Double,
    y: Double,
    w: Double,
    h: Double,
    limitX: Double,
    color: DashColor,
    period: Double,
    stripe: Double
) {
    let p = DashPath()
    let slant = h
    var sx = x - h
    while sx < x + w {
        let ax = dMax(x, sx)
        let bx = dMax(x, sx + stripe)
        let cx = dMin(limitX, sx + stripe + slant)
        let dx = dMin(limitX, sx + slant)
        if cx > ax && dx > ax {
            p.moveTo(ax, y + h)
            p.lineTo(bx, y + h)
            p.lineTo(cx, y)
            p.lineTo(dx, y)
            p.close()
        }
        sx += period
    }
    canvas.fillPath(path: p, color: color)
}

private func rdShiftBanner(
    canvas: DashCanvas,
    pal: RdPalette,
    x0: Double,
    t: Double,
    fromKey: String,
    toKey: String,
    up: Bool,
    accent: DashColor
) {
    let w = 464.0
    let barY = 118.3
    let barH = 25.0
    let bodyY = barY + barH
    let bodyH = 130.9
    let lineY = 275.0
    let lineH = 2.4
    let alpha = dClamp(t / 0.15, 0.0, 1.0) * (1.0 - dClamp((t - 0.78) / 0.15, 0.0, 1.0))
    if alpha <= 0.004 {
        return
    }
    let sweep = dClamp(t / 0.18, 0.0, 1.0)
    let prog = dLerp(0.30, 1.0, smoothstep(dClamp((t - 0.05) / 0.57, 0.0, 1.0)))
    let ink = rgba(20.0, 8.0, 4.0)
    let body = rgba(7.0, 2.0, 12.0)

    // 主体 + 顶栏（从左扫入）+ 底边线
    canvas.fillRect(rect: DashRect(x: x0, y: bodyY, width: w, height: bodyH), color: withAlpha(body, 0.96 * alpha))
    canvas.fillRect(rect: DashRect(x: x0, y: barY, width: w * sweep, height: barH), color: withAlpha(accent, alpha))
    canvas.fillRect(rect: DashRect(x: x0, y: lineY, width: w * sweep, height: lineH), color: withAlpha(accent, alpha))

    // 顶栏右侧 45° 黑色斜纹
    rdShiftStripes(
        canvas: canvas, x: x0 + 378.4, y: barY + 6.7, w: 85.6 * sweep, h: 13.3,
        limitX: x0 + w, color: withAlpha(ink, alpha), period: 17.0, stripe: 7.9
    )

    // 顶栏文字：換檔 GEAR UP — 01 → 02
    var dirText = "DOWN"
    if up {
        dirText = "UP"
    }
    rdText(canvas: canvas,
        text: "換檔 GEAR " + dirText + " — " + rdShiftTag(key: fromKey) + " → " + rdShiftTag(key: toKey),
        x: x0 + 13.3, y: barY + 13.4,
        size: 13.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha),
        align: DashTextAlign.left, kern: 1.6
    )

    // 巨型档位字符（机甲字体 + 水平压缩 + 扫描线）
    canvas.save()
    canvas.translate(dx: x0 + 49.0, dy: 210.0)
    canvas.scale(sx: 0.53, sy: 1.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let letterSize = strLen(toKey) > 1 ? 96.0 : 141.0
    rdText(canvas: canvas,
        text: toKey, x: 0.0, y: 0.0,
        size: letterSize, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha),
        align: DashTextAlign.center, skew: -0.10
    )
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.restore()
    rdScanlines(
        canvas: canvas, x: x0 + 28.0, y: 159.0, w: 42.0, h: 102.0,
        color: withAlpha(body, 0.30 * alpha), period: 2.8, thick: 1.3
    )

    // 中文档位名（水平压缩）
    canvas.save()
    canvas.translate(dx: x0 + 97.1, dy: 197.5)
    canvas.scale(sx: 0.64, sy: 1.0)
    rdText(canvas: canvas,
        text: rdShiftName(key: toKey), x: 0.0, y: 0.0,
        size: 83.0, weight: DashFontWeight.heavy, color: withAlpha(pal.white, alpha),
        align: DashTextAlign.left
    )
    canvas.restore()

    // MODE · DRIVE
    rdText(canvas: canvas,
        text: "MODE · " + rdShiftMode(key: toKey), x: x0 + 101.3, y: 249.6,
        size: 15.5, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha),
        align: DashTextAlign.left, kern: 3.2
    )

    // 右侧三行：舊檔 / 新檔 / 同步
    let rowX = x0 + 348.0
    let letterX = x0 + 384.0
    let nameX = x0 + 403.0
    let rowSize = 11.0
    rdText(canvas: canvas,
        text: "舊檔", x: rowX, y: 172.9,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, 0.78 * alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: fromKey, x: letterX, y: 172.9,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: rdShiftName(key: fromKey), x: nameX, y: 172.9,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "新檔", x: rowX, y: 192.9,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, 0.78 * alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: toKey, x: letterX, y: 192.9,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: rdShiftName(key: toKey), x: nameX, y: 192.9,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "同步", x: rowX, y: 213.3,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, 0.78 * alpha),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: fmt0(prog * 100.0) + "%", x: letterX, y: 213.3,
        size: rowSize, weight: DashFontWeight.bold, color: withAlpha(pal.white, alpha),
        align: DashTextAlign.left
    )

    // 进度条
    let pbX = x0 + 349.0
    let pbW = 108.2
    let pbY = 244.2
    let pbH = 9.1
    canvas.fillRect(rect: DashRect(x: pbX, y: pbY, width: pbW, height: pbH), color: withAlpha(rgba(255.0, 255.0, 255.0), 0.10 * alpha))
    canvas.fillRect(rect: DashRect(x: pbX, y: pbY, width: pbW * prog, height: pbH), color: withAlpha(accent, alpha))
    canvas.strokePath(
        path: rdRectPath(rect: DashRect(x: pbX, y: pbY, width: pbW, height: pbH)),
        color: withAlpha(pal.white, 0.55 * alpha), lineWidth: 1.2,
        cap: DashLineCap.butt, join: DashLineJoin.miter, dash: nil
    )
}

// MARK: - 开机自检（投送建立 / 整车电源 OFF→ON 时播放）
//
// 1:1 复刻原型视频开头两屏：左侧逐行自检清单 + 右侧三核表決六边形，
// 随后切到「起動」标题卡，再交回主仪表。状态机沿用官方 Freedom 主题的口径：
// 仅在投送已连接（dashboardConnected）时触发，静态快照 / 画廊预览不触发。

private func rdBootLabel(_ i: Int) -> String {
    if i == 0 {
        return "BOOT SEQUENCE"
    }
    if i == 1 {
        return "VCU 主控"
    }
    if i == 2 {
        return "BMS 电池"
    }
    if i == 3 {
        return "MCU 電機"
    }
    if i == 4 {
        return "TPMS 胎壓"
    }
    if i == 5 {
        return "GPS 定位"
    }
    if i == 6 {
        return "4G 網路"
    }
    if i == 7 {
        return "LCD 854x480"
    }
    if i == 8 {
        return "HEX FIELD"
    }
    if i == 9 {
        return "CORE VOTE"
    }
    return "SYNC"
}

private func rdBootValue(_ i: Int) -> String {
    if i == 0 {
        return "START"
    }
    if i == 8 {
        return "ONLINE"
    }
    if i == 9 {
        return "3/3"
    }
    if i == 10 {
        return "READY"
    }
    return "OK"
}

private func rdBootLabelEnd(_ i: Int) -> Double {
    if i == 0 {
        return 123.6
    }
    if i == 1 {
        return 81.3
    }
    if i == 2 {
        return 79.7
    }
    if i == 3 {
        return 83.0
    }
    if i == 4 {
        return 90.4
    }
    if i == 5 {
        return 78.0
    }
    if i == 6 {
        return 74.7
    }
    if i == 7 {
        return 107.9
    }
    if i == 8 {
        return 92.9
    }
    if i == 9 {
        return 89.6
    }
    return 52.3
}

private func rdFlatHexPath(cx: Double, cy: Double, r: Double) -> DashPath {
    let p = DashPath()
    p.moveTo(cx - r, cy)
    p.lineTo(cx - r * 0.5, cy - r * 0.866)
    p.lineTo(cx + r * 0.5, cy - r * 0.866)
    p.lineTo(cx + r, cy)
    p.lineTo(cx + r * 0.5, cy + r * 0.866)
    p.lineTo(cx - r * 0.5, cy + r * 0.866)
    p.close()
    return p
}

private func rdBootChecklist(canvas: DashCanvas, pal: RdPalette, elapsed: Double) {
    let x0 = 28.2
    let valueX = 231.4
    let y0 = 82.5
    let pitch = 21.87
    let size = 11.0
    rdText(canvas: canvas,
        text: "RIDE DASH OS v0.5-EVA DRAFT", x: x0, y: 60.4,
        size: size, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left, kern: 1.3
    )
    var i = 0
    while i < 11 {
        let cy = y0 + toDouble(i) * pitch
        let t = elapsed - (0.08 + toDouble(i) * 0.13)
        if t >= 0.0 {
            let labelEnd = x0 + (rdBootLabelEnd(i) - x0) * rdFontScale
            rdText(canvas: canvas,
                text: rdBootLabel(i), x: x0, y: cy,
                size: size, weight: DashFontWeight.bold, color: pal.orange,
                align: DashTextAlign.left
            )
            // 引导点线：随时间逐段打出
            let leadEnd = dMin(valueX - 6.0, labelEnd + 4.0 + t * 420.0)
            if leadEnd > labelEnd + 4.0 {
                let p = DashPath()
                p.moveTo(labelEnd + 4.0, cy)
                p.lineTo(leadEnd, cy)
                canvas.strokePath(
                    path: p, color: pal.orange, lineWidth: 1.5,
                    cap: DashLineCap.butt, join: DashLineJoin.miter, dash: [1.6, 3.4]
                )
            }
            if t >= 0.22 {
                var vCol = pal.green
                if i == 0 {
                    vCol = pal.orange
                }
                rdText(canvas: canvas,
                    text: rdBootValue(i), x: valueX, y: cy,
                    size: size, weight: DashFontWeight.bold, color: vCol,
                    align: DashTextAlign.left
                )
            }
        }
        i += 1
    }
}

private func rdBootTriCore(canvas: DashCanvas, pal: RdPalette, elapsed: Double, shiftX: Double) {
    let ink = rgba(26.0, 10.0, 4.0)
    canvas.save()
    canvas.translate(dx: shiftX, dy: 0.0)
    rdText(canvas: canvas,
        text: "三核表決 TRI-CORE VOTE", x: 553.0, y: 89.2,
        size: 11.0, weight: DashFontWeight.bold, color: pal.orange,
        align: DashTextAlign.left, kern: 0.6
    )
    var i = 0
    while i < 3 {
        let t = elapsed - (0.3 + toDouble(i) * 0.1)
        if t >= 0.0 {
            var cx = 608.0
            var cy = 156.0
            if i == 1 {
                cx = 728.0
            }
            if i == 2 {
                cx = 664.0
                cy = 256.0
            }
            let approved = elapsed >= (1.2 + toDouble(i) * 0.35)
            var fill = pal.orange
            if approved {
                fill = pal.green
            }
            canvas.fillPath(path: rdFlatHexPath(cx: cx, cy: cy, r: 56.0), color: fill)
            var head = "核心·壹"
            var tail = "C-01"
            if i == 1 {
                head = "核心·貳"
                tail = "C-02"
            }
            if i == 2 {
                head = "核心·參"
                tail = "C-03"
            }
            rdText(canvas: canvas,
                text: head, x: cx, y: cy - 21.0,
                size: 12.0, weight: DashFontWeight.bold, color: ink,
                align: DashTextAlign.center
            )
            if approved {
                rdText(canvas: canvas,
                    text: "承認", x: cx, y: cy + 8.0,
                    size: 30.0, weight: DashFontWeight.heavy, color: ink,
                    align: DashTextAlign.center
                )
            } else {
                rdText(canvas: canvas,
                    text: "審議中", x: cx, y: cy + 8.0,
                    size: 24.0, weight: DashFontWeight.heavy, color: ink,
                    align: DashTextAlign.center
                )
            }
            rdText(canvas: canvas,
                text: tail, x: cx, y: cy + 34.0,
                size: 10.0, weight: DashFontWeight.bold, color: ink,
                align: DashTextAlign.center
            )
        }
        i += 1
    }
    canvas.restore()
}

private func rdBootEngage(
    canvas: DashCanvas,
    pal: RdPalette,
    t: Double,
    gx0: Double,
    gy0: Double,
    gw: Double,
    gh: Double
) {
    // 淡出：最后 0.25s 收到黑场，再交回主仪表
    let fade = dClamp(1.0 - (t - 0.55) / 0.25, 0.0, 1.0)
    canvas.fillRect(rect: DashRect(x: gx0, y: gy0, width: gw, height: gh), color: rgba(0.0, 0.0, 0.0))
    canvas.fillRect(
        rect: DashRect(x: gx0, y: 100.0, width: gw, height: 44.0),
        color: withAlpha(rgba(255.0, 255.0, 255.0), 0.05 * fade)
    )
    rdText(canvas: canvas,
        text: "RIDE DASH — SYSTEM 01", x: 91.3, y: 103.8,
        size: 11.0, weight: DashFontWeight.bold, color: withAlpha(pal.orange, fade),
        align: DashTextAlign.left, kern: 2.0
    )
    rdText(canvas: canvas,
        text: "起動", x: 89.6, y: 241.2,
        size: 147.0, weight: DashFontWeight.heavy, color: withAlpha(pal.white, fade),
        align: DashTextAlign.left
    )
    // 扫描线质感
    var yy = gy0 + 3.0
    while yy < gy0 + gh {
        canvas.fillRect(
            rect: DashRect(x: gx0, y: yy, width: gw, height: 1.2),
            color: withAlpha(rgba(0.0, 0.0, 0.0), 0.34 * fade)
        )
        yy += 3.0
    }
    rdText(canvas: canvas,
        text: "系統同步開始", x: 91.0, y: 375.0,
        size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pal.white, fade),
        align: DashTextAlign.left
    )
    rdText(canvas: canvas,
        text: "ENGAGE", x: 320.0, y: 376.0,
        size: 22.0, weight: DashFontWeight.bold, color: withAlpha(pal.orange, fade),
        align: DashTextAlign.left, kern: 1.5
    )
}

private func rdBootPage(
    canvas: DashCanvas,
    pal: RdPalette,
    elapsed: Double,
    gx0: Double,
    gy0: Double,
    gw: Double,
    gh: Double,
    shiftX: Double
) {
    if elapsed < 2.3 {
        canvas.save()
        canvas.translate(dx: gx0, dy: gy0)
        rdHexGrid(
            canvas: canvas, w: gw, h: gh,
            line: pal.hexLine, accent: pal.hexFill, accentFill: pal.hexAccentFill
        )
        canvas.restore()
        rdBootChecklist(canvas: canvas, pal: pal, elapsed: elapsed)
        rdBootTriCore(canvas: canvas, pal: pal, elapsed: elapsed, shiftX: shiftX)
    } else {
        rdBootEngage(canvas: canvas, pal: pal, t: elapsed - 2.3, gx0: gx0, gy0: gy0, gw: gw, gh: gh)
    }
}

// MARK: - 氮气加速全屏特效（nitroEntry: drawRideDashNitroEffect）
//
// 原型「超載」整屏页：不透明紫底 + 提亮蜂巢网格 + 上二下三浅斜错位警示条
// （黑字滚动 + 按档位变化的斜纹）+ 巨型切角车速。特效可见期间宿主跳过基础主题，
// 避免底层车速与氮气车速形成重影。

private func rdNitroStrip(
    canvas: DashCanvas,
    centerY: Double,
    h: Double,
    slope: Double,
    xShift: Double,
    size: Double,
    wordA: String,
    wordAW: Double,
    wordB: String,
    wordBX: Double,
    wordBW: Double,
    period: Double,
    offset: Double,
    gx0: Double,
    gw: Double,
    mix: Double,
    slantK: Double
) {
    let bandBg = withAlpha(rgba(238.0, 180.0, 54.0), mix)
    let ink = withAlpha(rgba(42.0, 14.0, 0.0), mix)
    let midX = gx0 + gw * 0.5
    let x0 = gx0 - 100.0 + xShift
    let x1 = gx0 + gw + 100.0 + xShift
    let y0 = centerY + slope * (x0 - midX)
    let y1 = centerY + slope * (x1 - midX)

    // 每条都是独立的浅斜平行四边形；上下采用相反 slope，组成扁平 X 的视觉方向。
    let band = DashPath()
    band.moveTo(x0, y0 - h * 0.5)
    band.lineTo(x1, y1 - h * 0.5)
    band.lineTo(x1, y1 + h * 0.5)
    band.lineTo(x0, y0 + h * 0.5)
    band.close()
    canvas.fillPath(path: band, color: bandBg)

    // 档位斜纹跟随本条斜率，避免黑纹越出黄色条。
    let stripePeriod = 21.2
    let stripeW = 8.7
    let slant = h * slantK
    var sx = x0 - slant
    while sx < x1 {
        let by = centerY + slope * (sx - midX)
        let p = DashPath()
        p.moveTo(sx, by + h * 0.5)
        p.lineTo(sx + stripeW, by + slope * stripeW + h * 0.5)
        p.lineTo(sx + stripeW + slant, by + slope * (stripeW + slant) - h * 0.5)
        p.lineTo(sx + slant, by + slope * slant - h * 0.5)
        p.close()
        canvas.fillPath(path: p, color: ink)
        sx += stripePeriod
    }

    // 字板、词距、组周期和滚动偏移统一使用氮气专用 1.10 倍，避免相邻词叠字。
    let drawPeriod = period * rdNitroFontScale
    let drawOffset = offset * rdNitroFontScale
    let drawWordAW = wordAW * rdNitroFontScale
    let drawWordBX = wordBX * rdNitroFontScale
    let drawWordBW = wordBW * rdNitroFontScale
    var k = -3
    while toDouble(k) * drawPeriod - drawOffset < gw + drawPeriod * 2.0 {
        let bx = gx0 + toDouble(k) * drawPeriod - drawOffset + xShift
        let plateA = DashPath()
        let ax0 = bx - 6.0
        let ax1 = bx + drawWordAW + 6.0
        let ay0 = centerY + slope * (ax0 - midX)
        let ay1 = centerY + slope * (ax1 - midX)
        plateA.moveTo(ax0, ay0 - h * 0.5)
        plateA.lineTo(ax1, ay1 - h * 0.5)
        plateA.lineTo(ax1, ay1 + h * 0.5)
        plateA.lineTo(ax0, ay0 + h * 0.5)
        plateA.close()
        canvas.fillPath(path: plateA, color: bandBg)
        rdNitroText(
            canvas: canvas, text: wordA, x: bx, y: centerY + slope * (bx - midX),
            size: size, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left
        )
        if strLen(wordB) > 0 {
            let wordX = bx + drawWordBX
            let plateB = DashPath()
            let bx0 = wordX - 6.0
            let bx1 = wordX + drawWordBW + 6.0
            let by0 = centerY + slope * (bx0 - midX)
            let by1 = centerY + slope * (bx1 - midX)
            plateB.moveTo(bx0, by0 - h * 0.5)
            plateB.lineTo(bx1, by1 - h * 0.5)
            plateB.lineTo(bx1, by1 + h * 0.5)
            plateB.lineTo(bx0, by0 + h * 0.5)
            plateB.close()
            canvas.fillPath(path: plateB, color: bandBg)
            rdNitroText(
                canvas: canvas, text: wordB, x: wordX, y: centerY + slope * (wordX - midX),
                size: size, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left
            )
        }
        k += 1
    }
}

private func rdNitroBands(
    canvas: DashCanvas,
    gx0: Double,
    gw: Double,
    now: Double,
    mix: Double,
    slantK: Double
) {
    // 上二：独立的「超載」浅斜条，不同滚动方向并横向错开。
    let offA = dRem(dAbs(now) * 46.0, 126.0)
    let offB = dRem(dAbs(now) * 38.0, 126.0)
    rdNitroStrip(
        canvas: canvas, centerY: 32.0, h: 36.0, slope: 0.020, xShift: -18.0,
        size: 37.0, wordA: "超載", wordAW: 74.7, wordB: "", wordBX: 0.0, wordBW: 0.0,
        period: 126.0, offset: offA, gx0: gx0, gw: gw, mix: mix, slantK: slantK
    )
    rdNitroStrip(
        canvas: canvas, centerY: 80.0, h: 36.0, slope: 0.020, xShift: 18.0,
        size: 37.0, wordA: "超載", wordAW: 74.7, wordB: "", wordBX: 0.0, wordBW: 0.0,
        period: 126.0, offset: 126.0 - offB, gx0: gx0, gw: gw, mix: mix, slantK: slantK
    )

    // 下三：与顶部反向浅斜，间距大于条高；上下两组构成上下钝角、左右锐角的扁平 X。
    let offC = dRem(dAbs(now) * 52.0, 290.0)
    let offD = dRem(dAbs(now) * 41.0, 290.0)
    let offE = dRem(dAbs(now) * 34.0, 290.0)
    rdNitroStrip(
        canvas: canvas, centerY: 374.0, h: 30.0, slope: -0.020, xShift: -24.0,
        size: 30.0, wordA: "暴走", wordAW: 58.0, wordB: "氮氣驅動", wordBX: 149.3, wordBW: 124.0,
        period: 290.0, offset: offC, gx0: gx0, gw: gw, mix: mix, slantK: slantK
    )
    rdNitroStrip(
        canvas: canvas, centerY: 416.0, h: 30.0, slope: -0.020, xShift: 20.0,
        size: 30.0, wordA: "暴走", wordAW: 58.0, wordB: "氮氣驅動", wordBX: 149.3, wordBW: 124.0,
        period: 290.0, offset: 290.0 - offD, gx0: gx0, gw: gw, mix: mix, slantK: slantK
    )
    rdNitroStrip(
        canvas: canvas, centerY: 458.0, h: 30.0, slope: -0.020, xShift: -8.0,
        size: 30.0, wordA: "暴走", wordAW: 58.0, wordB: "氮氣驅動", wordBX: 149.3, wordBW: 124.0,
        period: 290.0, offset: offE, gx0: gx0, gw: gw, mix: mix, slantK: slantK
    )
}

/// 氮气警戒线斜度：每个档位进入氮气时歪的程度不同（1.0 = 45°，全部大于 1 表示比原型更歪）。
func rdNitroSlantK(label: String) -> Double {
    if label == "A" {
        return 1.22
    }
    if label == "E" || label == "1" {
        return 1.34
    }
    if label == "D" || label == "2" {
        return 1.50
    }
    if label == "S" || label == "3" {
        return 1.68
    }
    if label == "4" {
        return 1.86
    }
    if label == "X1" {
        return 1.60
    }
    if label == "X2" {
        return 1.78
    }
    if label == "R" {
        return 1.42
    }
    if label == "N" {
        return 1.26
    }
    return 1.50
}

public func drawRideDashNitroEffect(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.006 {
        return
    }
    // 整页可见度：保持期恒为 1，退出时随 activeMix 淡出，且全程不透明（不透出渲染器黑底）。
    let pageA = dClamp(mix / 0.62, 0.0, 1.0)
    let sp = ctx.screen
    let ws = dMax(0.25, sp.width / 848.0)
    let hs = dMax(0.25, sp.height / 480.0)
    let uni = dMin(ws, hs)
    let offX = (sp.width - 848.0 * uni) * 0.5
    let offY = (sp.height - 480.0 * uni) * 0.5
    let gx0 = -offX / uni
    let gy0 = -offY / uni
    let gw = sp.width / uni
    let gh = sp.height / uni
    let pal = rdPalette()
    let bg = rgba(33.0, 6.0, 49.0)
    let now = ctx.now
    let speedInt = iMax(0, roundInt(ctx.s.speedKmh))

    canvas.save()
    canvas.fillRect(
        rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
        color: withAlpha(mixColor(pal.bg, bg, pageA), pageA)
    )
    canvas.translate(dx: offX, dy: offY)
    canvas.scale(sx: uni, sy: uni)

    canvas.save()
    canvas.translate(dx: gx0, dy: gy0)
    rdHexGrid(
        canvas: canvas, w: gw, h: gh,
        line: rgba(190.0, 140.0, 255.0, 0.34 * pageA),
        accent: rgba(190.0, 140.0, 255.0, 0.0),
        accentFill: withAlpha(pal.orange, 0.0)
    )
    // 中段不加额外信息，只提高底网格与双层扩散波的可见度。
    let waveT = ctx.fx.effectTime
    rdHexWave(
        canvas: canvas, w: gw, h: gh,
        phase: waveT * 1.75 + 0.12, strength: 1.0 * pageA, band: 0.42,
        color: rgba(255.0, 198.0, 74.0)
    )
    rdHexWave(
        canvas: canvas, w: gw, h: gh,
        phase: waveT * 1.12 + 0.55, strength: 0.70 * pageA, band: 0.38,
        color: rgba(198.0, 150.0, 255.0)
    )
    canvas.restore()

    var gearLabel = ""
    if ctx.s.vehicleGear.hasData {
        gearLabel = ctx.s.vehicleGear.label
    }
    let slantK = rdNitroSlantK(label: gearLabel)
    rdNitroBands(canvas: canvas, gx0: gx0, gw: gw, now: now, mix: pageA, slantK: slantK)

    // 巨型切角车速（幽灵零补位）：从主界面车速位置与字号连续放大到氮气尺寸，退场时连续缩回。
    let zoomRaw = dClamp(ctx.fx.effectTime / 0.62, 0.0, 1.0)
    let zoomInv = 1.0 - zoomRaw
    let zoomEased = 1.0 - zoomInv * zoomInv * zoomInv
    let zoomK = dMin(zoomEased, mix)
    let drift = dClamp((ctx.fx.effectTime - 0.62) / 2.6, 0.0, 1.0) * 0.025
    let speedU = dLerp(1.5621, 2.331, zoomK) * (1.0 + drift * zoomK)
    rdDrawIntGroup(
        canvas: canvas, value: speedInt, cells: 3,
        rightX: dLerp(536.0, 592.4, zoomK), top: dLerp(110.0, 111.7, zoomK), u: speedU,
        bright: withAlpha(pal.white, pageA), ghost: withAlpha(mixColor(bg, pal.white, 0.10), pageA), scan: withAlpha(bg, 0.30 * pageA),
        fontScale: dLerp(rdFontScale, rdNitroFontScale, zoomK)
    )
    // 氮气单位使用独立 1.10 倍，并放在车速右侧，避开下方三条警戒带。
    rdNitroText(canvas: canvas,
        text: "KM/H", x: 620.0, y: 298.0,
        size: 32.0, weight: DashFontWeight.heavy, color: withAlpha(pal.white, pageA),
        align: DashTextAlign.left, skew: -0.14, kern: 1.2
    )
    rdNitroText(canvas: canvas,
        text: "時速", x: 620.0, y: 332.0,
        size: 18.0, weight: DashFontWeight.bold, color: withAlpha(pal.orange, pageA),
        align: DashTextAlign.left
    )
    canvas.restore()
}
