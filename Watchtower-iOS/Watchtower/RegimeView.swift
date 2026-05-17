//
//  RegimeView.swift
//  态势 sub-tab — 顶层 verdict + PulseRing + 群组列表 + 盯什么 watch list
//

import SwiftUI

struct RegimeView: View {
    let regime = MockData.regime

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // 一句话结论
            verdict

            // Pulse Ring (无外框，让图占满宽度) + 群组列表
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("走势聚类 · 相对 BTC")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(0.6)
                        .foregroundColor(.wText3)
                    Spacer()
                    Text("按 co-movement 自动分群")
                        .font(.wMono(10))
                        .foregroundColor(.wText3)
                }
                .padding(.horizontal, 2)

                PulseRing(regime: regime)

                // 解读 box (只保留左侧 accent strip)
                Text("5 个群都跑赢 BTC。**领涨群（WIF / PEPE / BONK）涨得最猛 — 投机情绪在回来**。")
                    .font(.system(size: 11.5))
                    .foregroundColor(.wText2)
                    .padding(.leading, 8)
                    .padding(.vertical, 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(Rectangle().fill(Color.wBull).frame(width: 2), alignment: .leading)

                // 群组成员列表 (保留容器边框 — 它本身就是分组语义)
                clusterList
            }

            // 盯什么 watch list (无 outer card, 用 divider 紧凑)
            Text("接下来盯这 3 个信号")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.wText3)
                .padding(.leading, 4)
                .padding(.top, 4)
            VStack(spacing: 0) {
                ForEach(Array(regime.watchSignals.enumerated()), id: \.element.id) { i, signal in
                    watchRow(signal)
                    if i < regime.watchSignals.count - 1 {
                        Rectangle().fill(Color.wLine).frame(height: 0.5)
                            .padding(.leading, 30)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.wBg1)
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wLine, lineWidth: 1))
            )
        }
    }

    // MARK: - Verdict 卡

    private var verdict: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(regime.type.label)
                    .font(.system(size: 10.5, weight: .bold))
                    .tracking(1.5)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(RoundedRectangle(cornerRadius: 5).fill(regime.type.color))
                Spacer()
                Text("置信度 \(regime.confidence)%").font(.wMono(11)).foregroundColor(.wText3)
            }
            Text(regime.headline)
                .font(.system(size: 18, weight: .bold))
                .lineSpacing(2)
                .foregroundColor(.wText)
            Text(regime.summary)
                .font(.system(size: 13))
                .foregroundColor(.wText2)
                .lineSpacing(2)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(regime.type.color.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(regime.type.color.opacity(0.28), lineWidth: 1)
                )
        )
    }

    // MARK: - 群组成员列表

    private var clusterList: some View {
        VStack(spacing: 0) {
            ForEach(Array(regime.clusters.enumerated()), id: \.element.id) { i, cluster in
                if i > 0 {
                    Rectangle().fill(Color.wLine)
                        .frame(height: 0.5)
                }
                HStack(spacing: 8) {
                    Circle().fill(cluster.color).frame(width: 8, height: 8)
                    Text(cluster.name)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.wText)
                        .frame(width: 52, alignment: .leading)
                    Text(formatPct(cluster.avgChange))
                        .font(.wMono(11.5, weight: .bold))
                        .foregroundColor(cluster.avgChange >= 1 ? .wBull : .wText2)
                        .frame(width: 44, alignment: .leading)
                    Spacer()
                    Text(cluster.symbols.joined(separator: " · "))
                        .font(.wMono(10.5))
                        .foregroundColor(.wText3)
                        .lineLimit(1)
                }
                .padding(.vertical, 8)
            }
        }
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.wBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color.wLine, lineWidth: 1)
                )
        )
    }

    // MARK: - watch list row

    private func watchRow(_ signal: WatchSignal) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Circle().fill(signal.level.color)
                .frame(width: 9, height: 9)
                .padding(.top, 6)
                .shadow(color: signal.level.color, radius: 4)
            VStack(alignment: .leading, spacing: 4) {
                Text(signal.trigger)
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.wText)
                Text(signal.consequence)
                    .font(.system(size: 11.5))
                    .foregroundColor(.wText3)
            }
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 12)
    }

    private func formatPct(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(v < 10 ? String(format: "%.1f", v) : "\(Int(round(v)))")%"
    }
}

#Preview {
    ScrollView {
        RegimeView()
            .padding()
    }
    .background(Color.wBg)
}
