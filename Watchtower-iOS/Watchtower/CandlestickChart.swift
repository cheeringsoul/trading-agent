//
//  CandlestickChart.swift
//  K 线图 — Canvas 绘制，支持 MA 叠加、突破位、当前价 tag、可选 volume 子图
//

import SwiftUI

struct CandlestickChart: View {
    let candles: [Candle]
    var breakoutLevel: Double? = nil      // 突破位虚线
    var showMA: Bool = false              // 是否叠加 MA 线 (7/25/99)
    var showVolume: Bool = false          // 是否显示成交量子图
    var compact: Bool = false             // 紧凑模式 (用在 Focus Card)
    var currentPriceLabel: Bool = true

    var body: some View {
        Canvas { ctx, size in
            draw(ctx: ctx, size: size)
        }
        .frame(height: compact ? 100 : (showVolume ? 300 : 200))
    }

    // MARK: - 主绘制

    private func draw(ctx: GraphicsContext, size: CGSize) {
        guard !candles.isEmpty else { return }

        let mainHeight = showVolume ? size.height * 0.65 : size.height
        let volumeStart = mainHeight + 10
        let volumeHeight = size.height - volumeStart

        // 价格区间 (轻微 padding 让最高/最低不贴边)
        let highs = candles.map { $0.high }
        let lows  = candles.map { $0.low }
        let maxP = (highs.max() ?? 0) + (highs.max() ?? 0) * 0.005
        let minP = (lows.min() ?? 0) - (lows.min() ?? 0) * 0.005
        let pRange = max(maxP - minP, 0.0001)

        let chartWidth = size.width - 12  // 右边留 12 给标签
        let candleSpacing = chartWidth / CGFloat(candles.count)
        let candleWidth = candleSpacing * 0.65

        // y mapping
        func yOf(_ price: Double) -> CGFloat {
            mainHeight * (1 - CGFloat((price - minP) / pRange))
        }
        func xOf(_ i: Int) -> CGFloat {
            candleSpacing * (CGFloat(i) + 0.5)
        }

        // 1) 突破位虚线
        if let level = breakoutLevel {
            let y = yOf(level)
            var p = Path()
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: chartWidth, y: y))
            ctx.stroke(p, with: .color(.wAccent.opacity(0.65)),
                       style: StrokeStyle(lineWidth: 0.6, dash: [3, 3]))

            // 突破位文字
            ctx.draw(
                Text(String(format: "%.2f", level))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.wAccent),
                at: CGPoint(x: 22, y: y - 6)
            )
        }

        // 2) 突破 candle 高亮 (索引 14 在 mock data 里)
        if candles.count > 14 {
            let bx = xOf(14)
            let rect = CGRect(x: bx - candleWidth, y: 0, width: candleWidth * 2, height: mainHeight)
            ctx.fill(Path(rect), with: .color(.wAccent.opacity(0.08)))
        }

        // 3) 绘制每根 candle
        for (i, c) in candles.enumerated() {
            let x = xOf(i)
            let isBreakout = (i == 14)
            let lw: CGFloat = isBreakout ? 1.2 : 0.8

            // wick
            var wick = Path()
            wick.move(to: CGPoint(x: x, y: yOf(c.high)))
            wick.addLine(to: CGPoint(x: x, y: yOf(c.low)))
            ctx.stroke(wick, with: .color(c.color), lineWidth: lw)

            // body
            let bodyTop = yOf(max(c.open, c.close))
            let bodyBot = yOf(min(c.open, c.close))
            let bw = isBreakout ? candleWidth * 1.15 : candleWidth
            let bodyRect = CGRect(x: x - bw / 2, y: bodyTop,
                                  width: bw, height: max(bodyBot - bodyTop, 1))
            ctx.fill(Path(bodyRect), with: .color(c.color))
        }

        // 4) MA 线 (可选)
        if showMA {
            drawMA(ctx: ctx, period: 7,  color: Color(red: 0.96, green: 0.65, blue: 0.14),
                   xOf: xOf, yOf: yOf)
            drawMA(ctx: ctx, period: 25, color: Color(red: 0.93, green: 0.28, blue: 0.60),
                   xOf: xOf, yOf: yOf)
            drawMA(ctx: ctx, period: 99, color: .wViolet,
                   xOf: xOf, yOf: yOf)
        }

        // 5) 当前价标签
        if currentPriceLabel, let last = candles.last {
            let y = yOf(last.close)
            // 虚线 至右边
            var line = Path()
            line.move(to: CGPoint(x: 0, y: y))
            line.addLine(to: CGPoint(x: chartWidth, y: y))
            ctx.stroke(line, with: .color(last.color.opacity(0.5)),
                       style: StrokeStyle(lineWidth: 0.4, dash: [1, 2]))

            // 价格标签
            let labelWidth: CGFloat = compact ? 36 : 42
            let labelRect = CGRect(x: chartWidth - labelWidth + 4, y: y - 7,
                                   width: labelWidth, height: 14)
            ctx.fill(Path(roundedRect: labelRect, cornerRadius: 2), with: .color(last.color))
            ctx.draw(
                Text(String(format: "%.2f", last.close))
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.white),
                at: CGPoint(x: labelRect.midX, y: labelRect.midY)
            )
        }

        // 6) Volume sub-chart
        if showVolume {
            // 分隔线
            var sep = Path()
            sep.move(to: CGPoint(x: 0, y: volumeStart - 5))
            sep.addLine(to: CGPoint(x: chartWidth, y: volumeStart - 5))
            ctx.stroke(sep, with: .color(.wLine), lineWidth: 0.5)

            let maxV = candles.map { $0.volume }.max() ?? 1
            for (i, c) in candles.enumerated() {
                let h = CGFloat(c.volume / maxV) * volumeHeight * 0.95
                let x = xOf(i)
                let rect = CGRect(x: x - candleWidth / 2,
                                  y: volumeStart + (volumeHeight - h),
                                  width: candleWidth,
                                  height: h)
                ctx.fill(Path(rect), with: .color(c.color))
            }
        }
    }

    // MARK: - MA 计算 + 绘制

    private func drawMA(ctx: GraphicsContext, period: Int, color: Color,
                        xOf: (Int) -> CGFloat, yOf: (Double) -> CGFloat) {
        var path = Path()
        var started = false
        for i in 0..<candles.count {
            // 简单移动平均 (前 period 个 close 的平均)
            let start = max(0, i - period + 1)
            let slice = candles[start...i].map { $0.close }
            let avg = slice.reduce(0, +) / Double(slice.count)
            let pt = CGPoint(x: xOf(i), y: yOf(avg))
            if !started { path.move(to: pt); started = true }
            else { path.addLine(to: pt) }
        }
        ctx.stroke(path, with: .color(color),
                   style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round))
    }
}

#Preview {
    VStack(spacing: 16) {
        CandlestickChart(candles: MockData.solCandles, breakoutLevel: 178.50, compact: true)
            .cardStyle()
        CandlestickChart(candles: MockData.solCandles, breakoutLevel: 178.50,
                         showMA: true, showVolume: true)
            .cardStyle()
    }
    .padding()
    .background(Color.wBg)
}
