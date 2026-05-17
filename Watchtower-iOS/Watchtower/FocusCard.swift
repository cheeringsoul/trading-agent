//
//  FocusCard.swift
//  AI 焦点卡 — 异动 sub-tab 的 hero
//  内含：标题 + headline + 嵌入 mini K 线 (视觉证据) + 3 层 DISCOVER/UNDERSTAND/RISK + xref + 置信度
//

import SwiftUI

struct FocusCard: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Top tag
            HStack {
                HStack(spacing: 4) {
                    Circle().fill(Color.wAccent).frame(width: 6, height: 6)
                    Text("AI FOCUS · 当前最值得关注的市场变化")
                        .font(.system(size: 10.5, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(.wAccent)
                }
                Spacer()
                Text("UPDATED 2M AGO")
                    .font(.wMono(9.5))
                    .tracking(0.8)
                    .foregroundColor(.wText3)
            }

            // Symbol header
            HStack(spacing: 10) {
                SymbolAvatar(logo: MockData.sol.logo, size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text("SOL")
                        .font(.system(size: 15, weight: .bold))
                    HStack(spacing: 6) {
                        Text("$184.32").font(.wMono(11)).foregroundColor(.wText2)
                        Text("+8.4%").font(.wMono(11, weight: .bold)).foregroundColor(.wBull)
                    }
                }
                Spacer()
                Tag(text: "MOMENTUM EXPANSION", color: .wBull)
            }

            // Headline
            Text("AI 观察到 SOL 出现异常动量扩张，并伴随 L1 集群联动。")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.wText)
                .lineSpacing(2)

            // mini K 线 — 视觉证据
            Button(action: {
                app.selectedSymbol = MockData.sol
                app.showChartPage = true
            }) {
                VStack(spacing: 4) {
                    CandlestickChart(
                        candles: MockData.solCandles,
                        breakoutLevel: 178.50,
                        compact: true
                    )
                    HStack {
                        Text("SOL/USDT · 15m · 24h").font(.wMono(10)).foregroundColor(.wText3)
                        Spacer()
                        Text("查看完整 K 线 →")
                            .font(.wMono(10, weight: .bold))
                            .foregroundColor(.wAccent)
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.5))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color.wAccent.opacity(0.25), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)

            // 3-Layer 推理结构
            layer(num: "1", label: "DISCOVER",
                  text: "5 分钟成交量 +420%，突破 24h 区间。资金费率从 0.01% 翻正至 0.08%。",
                  highlight: .up)
            layer(num: "2", label: "UNDERSTAND",
                  text: "不是孤立行情 — SOL/TON/APT/SUI 同步联动，板块在轮动。CPI 偏鸽是底层背景。",
                  highlight: .none)
            layer(num: "3", label: "RISK",
                  text: "永续资金费率快速攀升，杠杆开始拥挤。回撤幅度可能更大。",
                  highlight: .down)

            // xref chips
            HStack(spacing: 6) {
                xrefChip(icon: "🪞", text: "L1 集群 · 4 个联动")
                xrefChip(icon: "📰", text: "CPI 偏鸽")
                xrefChip(icon: "🔄", text: "L1 板块 ↑")
            }
            .padding(.top, 8)

            // Confidence + 时间
            HStack {
                Text("2 分钟前").font(.wMono(11)).foregroundColor(.wText3)
                Spacer()
                ConfidenceBar(level: 4)
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: [.wAccent.opacity(0.12), .wInfo.opacity(0.04)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                Rectangle()
                    .fill(LinearGradient(colors: [.wAccent, .wInfo],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(height: 3)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(Color.wAccent.opacity(0.35), lineWidth: 1)
            )
        )
        .onTapGesture {
            app.selectedSymbol = MockData.sol
            app.showSymbolDetail = true
        }
    }

    enum HL { case up, down, none }

    private func layer(num: String, label: String, text: String, highlight: HL) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 5) {
                Text(num)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.wAccent)
                Text(label)
                    .font(.wMono(9.5, weight: .bold))
                    .tracking(0.8)
                    .foregroundColor(.wText3)
            }
            Text(text)
                .font(.system(size: 12.5))
                .foregroundColor(.wText2)
                .lineSpacing(2)
        }
    }

    private func xrefChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Text(icon).font(.system(size: 10))
            Text(text)
                .font(.wMono(11))
                .foregroundColor(.wText2)
        }
        .padding(.horizontal, 8).padding(.vertical, 3)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.wBg)
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.wLine, lineWidth: 1))
        )
    }
}

#Preview {
    FocusCard()
        .environmentObject(AppState())
        .padding()
        .background(Color.wBg)
}
