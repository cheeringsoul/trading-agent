//
//  SymbolDetailSheet.swift
//  Symbol Detail — 5 角度全景 (AI Summary + Similar + News + Buzz + Rotation) + 关键价位 + K 线 + CTA
//

import SwiftUI

struct SymbolDetailSheet: View {
    @EnvironmentObject var app: AppState
    let symbol: CryptoSymbol

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header

                // AI Summary
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("AI SUMMARY")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1)
                            .foregroundColor(.wAccent)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(RoundedRectangle(cornerRadius: 6).fill(Color.wAccent.opacity(0.12)))
                        Spacer()
                        Text("updated 2m ago").font(.wMono(10)).foregroundColor(.wText3)
                    }
                    (Text("动量扩张阶段。").fontWeight(.bold) +
                     Text("以 4× 成交量突破 $178.50 的 24h 区间。"))
                        .font(.system(size: 13)).lineSpacing(2)
                    Text("波动率偏高；现货量未完全确认这次以永续合约主导的拉升。")
                        .font(.system(size: 12)).foregroundColor(.wText2).lineSpacing(2)
                }
                .padding(.leading, 14).padding(.vertical, 4)
                .overlay(Rectangle().fill(Color.wAccent).frame(width: 2), alignment: .leading)

                SectionHeader(title: "SOL · 五角度全景")
                VStack(spacing: 0) {
                    miniAngle(icon: "🪞", title: "与 SOL 一起动",
                              body: "属于 L1 动量集群 — 4 个 peer 同步突破。",
                              link: "查看集群")
                    Rectangle().fill(Color.wLine).frame(height: 0.5)
                    miniAngle(icon: "📰", title: "动因解读",
                              body: "CPI 偏鸽意外 — 降息概率 38% → 64%。本轮拉升由大势驱动。",
                              link: "全部资讯")
                    Rectangle().fill(Color.wLine).frame(height: 0.5)
                    miniAngle(icon: "🔥", title: "社区在说什么",
                              body: "提及量 +45% · 情绪偏多但克制。尚无 FOMO 迹象 — 仍有上行空间。",
                              link: "更多舆情")
                    Rectangle().fill(Color.wLine).frame(height: 0.5)
                    miniAngle(icon: "🔄", title: "所处大势",
                              body: "资金从 BTC 流向 L1 山寨。L1 板块强度仅次于 Meme。",
                              link: "完整轮动")
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.wBg1)
                        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wLine, lineWidth: 1))
                )

                SectionHeader(title: "关键价位")
                VStack(spacing: 0) {
                    levelRow("阻力", "$192.40", "+4.4%", color: .wBear)
                    Divider().padding(.horizontal, 14)
                    levelRow("突破位", "$178.50", "守住", color: .wAccent)
                    Divider().padding(.horizontal, 14)
                    levelRow("支撑", "$172.10", "−6.6%", color: .wBull)
                }
                .cardStyle(padding: 0)

                SectionHeader(title: "K 线")
                CandlestickChart(candles: MockData.solCandles,
                                 breakoutLevel: 178.50,
                                 showMA: true,
                                 showVolume: false)
                    .cardStyle()

                // CTA
                HStack(spacing: 8) {
                    ctaBtn("问 Agent", primary: false) { app.showChat = true }
                    ctaBtn("查看 K 线", primary: true)  { app.showChartPage = true }
                }
                .padding(.top, 8)
            }
            .padding(16)
            .padding(.bottom, 40)
        }
        .background(Color.wBg)
    }

    // MARK: -

    private var header: some View {
        HStack(spacing: 12) {
            SymbolAvatar(logo: symbol.logo, size: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(symbol.pair).font(.system(size: 16, weight: .bold))
                Text("SOLANA · L1 公链").font(.wMono(11)).foregroundColor(.wText3)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "$%.2f", symbol.price))
                    .font(.wMono(17, weight: .bold))
                Text("+8.4% / 24h").font(.wMono(11)).foregroundColor(.wBull)
            }
        }
    }

    private func miniAngle(icon: String, title: String, body: String, link: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 6) {
                    Text(icon)
                    Text(title)
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.4)
                        .foregroundColor(.wText3)
                        .textCase(.uppercase)
                }
                Spacer()
                Text("\(link) →")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.wAccent)
            }
            Text(body).font(.system(size: 13)).foregroundColor(.wText).lineSpacing(2)
        }
        .padding(.horizontal, 12).padding(.vertical, 11)
    }

    private func levelRow(_ label: String, _ price: String, _ dist: String, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.system(size: 12))
            Spacer()
            HStack(spacing: 6) {
                Text(price).font(.wMono(13, weight: .semibold))
                Text(dist).font(.wMono(10)).foregroundColor(.wText3)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func ctaBtn(_ text: String, primary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(primary ? .white : .wText)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(primary ? Color.wAccent : Color.wBg2)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(primary ? Color.wAccent : Color.wLine, lineWidth: 1)
                        )
                )
        }
        .buttonStyle(.plain)
    }
}
