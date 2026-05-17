//
//  PulseRing.swift
//  Pulse Ring — 走势聚类的空间可视化
//  BTC 在中心，5 个走势群环绕，距离 = 偏离 BTC 幅度，颜色 = 方向
//  用 SwiftUI Canvas 绘制，性能比 SVG / Path 更好
//

import SwiftUI

struct PulseRing: View {
    let regime: RegimeState

    var body: some View {
        Canvas { ctx, size in
            let center = CGPoint(x: size.width / 2, y: size.height * 0.5)
            let maxR: CGFloat = min(size.width, size.height) * 0.4

            // 1) 背景同心圆 (距离参考)
            drawReferenceRings(ctx: ctx, center: center, maxR: maxR)

            // 2) 中心扩散光晕 (跟当前主色)
            drawCenterHalo(ctx: ctx, center: center, maxR: maxR)

            // 3) BTC → 各群的连接线 (淡)
            for cluster in regime.clusters {
                let p = clusterPoint(cluster: cluster, center: center, maxR: maxR)
                var line = Path()
                line.move(to: center)
                line.addLine(to: p)
                ctx.stroke(line, with: .color(.wLine2.opacity(0.4)), lineWidth: 0.5)
            }

            // 4) 各走势群节点
            for cluster in regime.clusters {
                drawCluster(ctx: ctx, cluster: cluster, center: center, maxR: maxR)
            }

            // 5) 中心 BTC 节点 (最后画，盖在线上面)
            drawBTCCenter(ctx: ctx, center: center, btcChange: regime.btcChange)
        }
        .frame(height: 260)
    }

    // MARK: - 节点位置 (极坐标 → 笛卡尔)

    private func clusterPoint(cluster: PriceCluster,
                              center: CGPoint, maxR: CGFloat) -> CGPoint {
        // angle 0 = 顶部 (北)，顺时针
        let radians = (cluster.angle - 90) * .pi / 180
        // 把 cluster.radius 这个"逻辑距离"(0-115)映射到画布的实际半径
        let r = (cluster.radius / 115) * maxR
        return CGPoint(
            x: center.x + cos(radians) * r,
            y: center.y + sin(radians) * r
        )
    }

    // MARK: - 绘制各部分

    private func drawReferenceRings(ctx: GraphicsContext, center: CGPoint, maxR: CGFloat) {
        for ratio in [0.4, 0.65, 1.0] {
            let r = maxR * ratio
            let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
            let path = Path(ellipseIn: rect)
            ctx.stroke(path, with: .color(.wLine.opacity(0.5)),
                       style: StrokeStyle(lineWidth: 0.5, dash: ratio == 1.0 ? [3, 4] : [2, 3]))
        }
    }

    private func drawCenterHalo(ctx: GraphicsContext, center: CGPoint, maxR: CGFloat) {
        // 中心扩散光 — 用 regime.type 的主色
        let haloColor = regime.type.color
        let halo = Path(ellipseIn: CGRect(x: center.x - maxR, y: center.y - maxR,
                                          width: maxR * 2, height: maxR * 2))
        ctx.fill(halo, with: .radialGradient(
            Gradient(stops: [
                .init(color: haloColor.opacity(0.18), location: 0),
                .init(color: haloColor.opacity(0), location: 1),
            ]),
            center: center,
            startRadius: 0,
            endRadius: maxR
        ))
    }

    private func drawCluster(ctx: GraphicsContext, cluster: PriceCluster,
                             center: CGPoint, maxR: CGFloat) {
        let pt = clusterPoint(cluster: cluster, center: center, maxR: maxR)
        let r = (cluster.size / 32) * 28  // 节点半径

        // 领涨群额外画一圈光晕
        if cluster.avgChange.magnitude >= 10 {
            let glowR = r + 8
            let halo = Path(ellipseIn: CGRect(x: pt.x - glowR, y: pt.y - glowR,
                                              width: glowR * 2, height: glowR * 2))
            ctx.fill(halo, with: .radialGradient(
                Gradient(stops: [
                    .init(color: cluster.color.opacity(0.5), location: 0),
                    .init(color: cluster.color.opacity(0), location: 1),
                ]),
                center: pt,
                startRadius: 0,
                endRadius: glowR
            ))
        }

        // 节点本体
        let node = Path(ellipseIn: CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2))
        ctx.fill(node, with: .color(cluster.color))

        // 节点文字 (用 ctx.draw + Text)
        let name = Text(cluster.name)
            .font(.system(size: r > 18 ? 10 : 9, weight: .bold))
            .foregroundColor(.white)
        let pct = Text(formatPct(cluster.avgChange))
            .font(.system(size: r > 18 ? 9 : 8.5, weight: .regular, design: .monospaced))
            .foregroundColor(.white.opacity(0.95))
        ctx.draw(name, at: CGPoint(x: pt.x, y: pt.y - 5))
        ctx.draw(pct,  at: CGPoint(x: pt.x, y: pt.y + 7))
    }

    private func drawBTCCenter(ctx: GraphicsContext, center: CGPoint, btcChange: Double) {
        let r: CGFloat = 32
        let circle = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        ctx.fill(circle, with: .color(.wText.opacity(0.9)))

        ctx.draw(
            Text("BTC").font(.system(size: 13, weight: .bold)).foregroundColor(.white),
            at: CGPoint(x: center.x, y: center.y - 5)
        )
        ctx.draw(
            Text(formatPct(btcChange))
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(.white.opacity(0.7)),
            at: CGPoint(x: center.x, y: center.y + 8)
        )
    }

    private func formatPct(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(Int(round(v)))%"
    }
}

#Preview {
    PulseRing(regime: MockData.regime)
        .padding()
        .background(Color.wBg1)
}
