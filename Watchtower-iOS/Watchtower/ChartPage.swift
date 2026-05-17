//
//  ChartPage.swift
//  K 线页 — 全屏看图 + 大块买/卖按钮
//

import SwiftUI

struct ChartPage: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var app: AppState
    let symbol: CryptoSymbol

    @State private var timeFrame: String = "15分"
    @State private var obSubTab: String = "委托订单"

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 12) {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .foregroundColor(.wText)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.wBg2).overlay(Circle().strokeBorder(Color.wLine, lineWidth: 1)))
                }
                .buttonStyle(.plain)

                HStack(spacing: 4) {
                    Text(symbol.pair).font(.system(size: 16, weight: .bold))
                    Image(systemName: "chevron.down").font(.system(size: 10)).foregroundColor(.wText3)
                }
                Spacer()
                Image(systemName: "sparkles").foregroundColor(.wAccent).font(.system(size: 20))
                Image(systemName: "star.fill").foregroundColor(.wWarn).font(.system(size: 20))
                Image(systemName: "bell").foregroundColor(.wText3).font(.system(size: 18))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color.wBg.overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .bottom))

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    priceSummary
                    timeFrameTabs
                    maLegend
                    CandlestickChart(candles: MockData.solCandles,
                                     breakoutLevel: 178.50,
                                     showMA: true,
                                     showVolume: true)
                        .padding(.horizontal, 8)
                        .background(Color.wBg1)
                    volLegend
                    // OB tabs
                    HStack(spacing: 22) {
                        ForEach(["委托订单", "最新成交"], id: \.self) { name in
                            Button(action: { obSubTab = name }) {
                                Text(name)
                                    .font(.system(size: 13, weight: obSubTab == name ? .bold : .medium))
                                    .foregroundColor(obSubTab == name ? .wText : .wText3)
                                    .padding(.vertical, 4)
                                    .overlay(alignment: .bottom) {
                                        Rectangle()
                                            .fill(obSubTab == name ? Color.wWarn : .clear)
                                            .frame(height: 2)
                                            .offset(y: 4)
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16).padding(.top, 14)

                    Group {
                        if obSubTab == "委托订单" { orderBook } else { recentTrades }
                    }
                    .padding(.horizontal, 16).padding(.top, 14)
                }
                .padding(.bottom, 30)
            }
            .scrollIndicators(.hidden)

            // 底部固定 买/卖
            HStack(spacing: 8) {
                Button(action: { app.tradeSide = .long; app.showTradePage = true }) {
                    Text("买入").font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.wBull))
                }
                .buttonStyle(.plain)
                Button(action: { app.tradeSide = .short; app.showTradePage = true }) {
                    Text("卖出").font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.wBear))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 22)
            .background(Color.wBg.overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .top))
        }
        .background(Color.wBg.ignoresSafeArea())
    }

    // MARK: -

    private var priceSummary: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .bottom, spacing: 4) {
                    Text(String(format: "%.2f", symbol.price))
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(symbol.change24h >= 0 ? .wBull : .wBear)
                    Text("↗").foregroundColor(.wBull).font(.system(size: 18))
                }
                HStack(spacing: 6) {
                    Text("$\(String(format: "%.2f", symbol.price))")
                        .font(.wMono(13)).foregroundColor(.wText2)
                    Text("+8.40%").font(.wMono(13, weight: .bold)).foregroundColor(.wBull)
                }
                HStack(spacing: 12) {
                    Text("L1 公链").font(.system(size: 11)).foregroundColor(.wWarn)
                    Text("·").foregroundColor(.wText3)
                    Text("动量突破").font(.system(size: 11)).foregroundColor(.wWarn)
                }
            }
            Spacer()
            LazyVGrid(columns: [GridItem(.flexible(), alignment: .trailing),
                                GridItem(.flexible(), alignment: .trailing)],
                      alignment: .trailing, spacing: 4) {
                gridStat("24h 最高", "186.40")
                gridStat("24h 量(SOL)", "4.82M")
                gridStat("24h 最低", "169.80")
                gridStat("24h 额", "8.90亿")
            }
            .padding(.top, 6)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
    }

    private func gridStat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(label).font(.wMono(10)).foregroundColor(.wText3)
            Text(value).font(.wMono(11, weight: .semibold))
        }
    }

    private var timeFrameTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 18) {
                ForEach(["分时", "15分", "1小时", "4小时", "1天", "更多 ▾"], id: \.self) { tf in
                    Button(action: { timeFrame = tf }) {
                        Text(tf)
                            .font(.system(size: 13, weight: timeFrame == tf ? .semibold : .regular))
                            .foregroundColor(timeFrame == tf ? .wText : .wText3)
                            .padding(.vertical, 8)
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(timeFrame == tf ? Color.wWarn : .clear)
                                    .frame(height: 2)
                            }
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 30)
                Text("深度").font(.system(size: 13)).foregroundColor(.wText3)
                Image(systemName: "chart.bar").foregroundColor(.wText3)
            }
            .padding(.horizontal, 16)
        }
        .background(
            Rectangle().fill(Color.wLine).frame(height: 1).opacity(0.6),
            alignment: .bottom
        )
    }

    private var maLegend: some View {
        HStack(spacing: 14) {
            Text("MA(7): 182.40").font(.wMono(11, weight: .semibold))
                .foregroundColor(Color(red: 0.96, green: 0.65, blue: 0.14))
            Text("MA(25): 178.65").font(.wMono(11, weight: .semibold))
                .foregroundColor(Color(red: 0.93, green: 0.28, blue: 0.60))
            Text("MA(99): 176.20").font(.wMono(11, weight: .semibold))
                .foregroundColor(.wViolet)
            Spacer()
        }
        .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 4)
    }

    private var volLegend: some View {
        HStack(spacing: 14) {
            Text("Vol: ").font(.wMono(11)).foregroundColor(.wText3) +
            Text("33,057").font(.wMono(11, weight: .bold)).foregroundColor(.wText)
            Text("MA(5): 32,913").font(.wMono(11)).foregroundColor(Color(red: 0.96, green: 0.65, blue: 0.14))
            Text("MA(10): 53,972").font(.wMono(11)).foregroundColor(.wViolet)
            Spacer()
        }
        .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 4)
    }

    // 盘口
    private var orderBook: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("价格 (USDT)").font(.wMono(10)).foregroundColor(.wText3)
                Spacer()
                Text("数量 (SOL)").font(.wMono(10)).foregroundColor(.wText3)
            }
            .padding(.bottom, 6)
            ForEach([
                (184.85, 128.4, 0.60), (184.72, 86.1, 0.42), (184.58, 204.2, 0.78),
                (184.45, 52.7, 0.31), (184.38, 110.5, 0.55)
            ], id: \.0) { (px, sz, depth) in
                obRow(px: px, sz: sz, depth: depth, isAsk: true)
            }
            HStack {
                Image(systemName: "arrow.up").foregroundColor(.wBull).font(.system(size: 11))
                Text("184.32").font(.wMono(15, weight: .bold))
                Text("≈ $184.32").font(.wMono(11)).foregroundColor(.wText3)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 7)
            .overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .top)
            .overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .bottom)
            ForEach([
                (184.28, 142.8, 0.64), (184.15, 78.3, 0.40), (184.02, 218.9, 0.82),
                (183.88, 65.4, 0.36), (183.75, 104.1, 0.52)
            ], id: \.0) { (px, sz, depth) in
                obRow(px: px, sz: sz, depth: depth, isAsk: false)
            }
        }
        .cardStyle(padding: 12)
    }

    private func obRow(px: Double, sz: Double, depth: Double, isAsk: Bool) -> some View {
        ZStack {
            GeometryReader { geo in
                Rectangle()
                    .fill((isAsk ? Color.wBear : Color.wBull).opacity(0.10))
                    .frame(width: geo.size.width * depth)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            HStack {
                Text(String(format: "%.2f", px))
                    .font(.wMono(11.5, weight: .semibold))
                    .foregroundColor(isAsk ? .wBear : .wBull)
                Spacer()
                Text(String(format: "%.1f", sz))
                    .font(.wMono(11.5)).foregroundColor(.wText2)
            }
        }
        .frame(height: 18)
        .padding(.vertical, 1)
    }

    private var recentTrades: some View {
        VStack(spacing: 0) {
            HStack {
                Text("价格 (USDT)").font(.wMono(10)).foregroundColor(.wText3)
                Spacer()
                Text("数量").font(.wMono(10)).foregroundColor(.wText3)
                Spacer()
                Text("时间").font(.wMono(10)).foregroundColor(.wText3)
            }
            .padding(.bottom, 6)
            .overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .bottom)

            let trades: [(Double, Double, String, Bool)] = [
                (184.32, 0.85, "14:23:18", true),
                (184.30, 1.20, "14:23:15", false),
                (184.35, 0.42, "14:23:10", true),
                (184.28, 2.50, "14:23:05", false),
                (184.32, 0.15, "14:22:58", true),
                (184.40, 1.10, "14:22:50", true),
                (184.25, 0.75, "14:22:42", false),
            ]
            ForEach(trades, id: \.2) { t in
                HStack {
                    Text(String(format: "%.2f", t.0))
                        .font(.wMono(11.5, weight: .semibold))
                        .foregroundColor(t.3 ? .wBull : .wBear)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(String(format: "%.2f", t.1)).font(.wMono(11.5))
                        .frame(maxWidth: .infinity, alignment: .center)
                    Text(t.2).font(.wMono(11)).foregroundColor(.wText3)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.vertical, 3)
            }
        }
        .cardStyle(padding: 12)
    }
}
