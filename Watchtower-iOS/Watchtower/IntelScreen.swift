//
//  IntelScreen.swift
//  情报页 — 6 个子 tab + 顶部"距上次"摘要 + AI 简报
//

import SwiftUI

enum IntelSubTab: String, Hashable {
    case regime, movers, similar, rotation, buzz, news
}

struct IntelScreen: View {
    @EnvironmentObject var app: AppState
    @State private var sub: IntelSubTab = .regime  // 默认进态势

    var body: some View {
        VStack(spacing: 0) {
            // 固定头部
            VStack(spacing: 10) {
                AwayBanner()
                BriefView()
                SubTabBar(
                    items: [
                        (.regime,   "态势"),
                        (.movers,   "异动"),
                        (.similar,  "联动"),
                        (.rotation, "轮动"),
                        (.buzz,     "舆情"),
                        (.news,     "资讯"),
                    ],
                    selected: $sub
                )
            }
            .padding(.top, 12)
            .padding(.horizontal, 12)
            .background(Color.wBg)

            // sub 内容
            ScrollView {
                Group {
                    switch sub {
                    case .regime:   RegimeView()
                    case .movers:   MoversView()
                    case .similar:  PlaceholderSub(name: "联动 · correlation clusters")
                    case .rotation: PlaceholderSub(name: "轮动 · relative-to-BTC 多线图")
                    case .buzz:     PlaceholderSub(name: "舆情 · 社区热度卡片")
                    case .news:     NewsView()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 110)
                .padding(.top, 10)
            }
            .scrollIndicators(.hidden)
        }
    }
}

// MARK: - 距上次摘要

struct AwayBanner: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Image(systemName: "clock.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.wInfo)
                Text("距上次 · 4 小时 12 分钟")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.4)
                    .foregroundColor(.wInfo)
                Spacer()
                Text("10:11 → 现在")
                    .font(.wMono(10))
                    .foregroundColor(.wText3)
            }
            VStack(alignment: .leading, spacing: 2) {
                bullet("BTC ", v1: "−1.8%", v1Color: .wBear, suffix: "，你的 SOL 持仓 ", v2: "+$45", v2Color: .wBull)
                bullet("ARB 触发清仓信号 → Agent 已自动止损（", v1: "$0.728", v1Color: .wText3)
                bullet("CPI 数据偏鸽，你的 ETH 仓位间接受益", v1: nil, v1Color: .clear)
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [.wInfo.opacity(0.06), .wAccent.opacity(0.03)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color.wInfo.opacity(0.22), lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func bullet(_ prefix: String, v1: String?, v1Color: Color,
                        suffix: String = "", v2: String = "", v2Color: Color = .clear) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•").foregroundColor(.wInfo).font(.system(size: 12, weight: .bold))
            (Text(prefix).foregroundColor(.wText)
             + (v1.map { Text($0).foregroundColor(v1Color).fontWeight(.bold) } ?? Text(""))
             + Text(suffix).foregroundColor(.wText)
             + Text(v2).foregroundColor(v2Color).fontWeight(.bold))
                .font(.system(size: 12.5))
                .lineSpacing(2)
        }
    }
}

// MARK: - AI 简报

struct BriefView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 5) {
                    Circle().fill(Color.wAccent).frame(width: 6, height: 6)
                    Text("AI 简报")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.wAccent)
                        .tracking(1)
                }
                Spacer()
                Text("2 分钟前 · 14:23").font(.wMono(10)).foregroundColor(.wText3)
            }
            (Text("出现短期反转信号。").fontWeight(.bold).foregroundColor(.wText)
             + Text("山寨强劲反弹，BTC 走平，稳定币转流入 — 风险偏好开始回升，但需 BTC 跟上确认。").foregroundColor(.wText2))
                .font(.system(size: 13.5))
                .lineSpacing(2)

            // lens row chips
            HStack(spacing: 6) {
                LensChip(text: "风险回升", style: .hot)
                LensChip(text: "Meme 领涨", style: .hot)
                LensChip(text: "BTC 走平", style: .neutral)
                LensChip(text: "稳定币流入", style: .hot)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient(colors: [.wAccent.opacity(0.10), .wInfo.opacity(0.03)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.wAccent.opacity(0.22), lineWidth: 1)
                )
        )
    }
}

struct LensChip: View {
    enum Style { case neutral, hot, warn, bear }
    let text: String
    let style: Style

    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 5, height: 5)
            Text(text).font(.system(size: 11)).foregroundColor(color)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(
            Capsule()
                .fill(color.opacity(0.07))
                .overlay(Capsule().strokeBorder(color.opacity(0.25), lineWidth: 1))
        )
    }

    private var color: Color {
        switch style {
        case .neutral: return .wText2
        case .hot:     return .wBull
        case .warn:    return .wWarn
        case .bear:    return .wBear
        }
    }
}

// MARK: - 占位 sub-tab

struct PlaceholderSub: View {
    let name: String
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "rectangle.dashed").font(.system(size: 32)).foregroundColor(.wText3)
            Text(name).font(.system(size: 13)).foregroundColor(.wText3)
            Text("照态势 / 异动 的模式可补全").font(.system(size: 11)).foregroundColor(.wText3.opacity(0.7))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 50)
        .cardStyle()
    }
}

#Preview {
    RootView()
}
