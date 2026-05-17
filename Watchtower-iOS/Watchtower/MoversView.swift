//
//  MoversView.swift
//  异动 sub-tab — AI 焦点卡 (with mini K 线) + 我的自选 mini 摘要 + 4 张背景异动 minor 卡片
//

import SwiftUI

struct MoversView: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 1) AI 焦点卡
            FocusCard()

            // 2) 我的自选 mini 摘要
            myWatchStrip

            // 3) 背景观察 BG section header
            Text("背景观察 · BACKGROUND · \(MockData.minorSignals.count)")
                .font(.wMono(9.5, weight: .regular))
                .tracking(2.2)
                .foregroundColor(.wText3)
                .padding(.top, 4)

            // 4) Minor 异动卡片 — 统一容器 + divider，去除独立框
            VStack(spacing: 0) {
                ForEach(Array(MockData.minorSignals.enumerated()), id: \.element.id) { i, signal in
                    MinorSignalCard(signal: signal)
                        .onTapGesture {
                            app.selectedSymbol = signal.symbol
                            app.showSymbolDetail = true
                        }
                    if i < MockData.minorSignals.count - 1 {
                        Rectangle().fill(Color.wLine).frame(height: 0.5)
                            .padding(.leading, 56)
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

    // MARK: - 我的自选 mini 摘要（去框版）

    private var myWatchStrip: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("我的自选 · 4 个有信号")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(.wText2)
                Spacer()
                Button { app.currentTab = .fav } label: {
                    Text("查看全部 →")
                        .font(.system(size: 11))
                        .foregroundColor(.wAccent)
                }
                .buttonStyle(.plain)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MockData.watchlist.filter { $0.hasAISignal || $0.hasAlertSignal }) { sym in
                        watchChip(sym)
                    }
                }
            }
        }
    }

    private func watchChip(_ sym: CryptoSymbol) -> some View {
        HStack(spacing: 6) {
            SymbolAvatar(logo: sym.logo, size: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(sym.ticker).font(.system(size: 11.5, weight: .bold))
                Text(formatPct(sym.change24h))
                    .font(.wMono(10, weight: .semibold))
                    .foregroundColor(sym.change24h >= 0 ? .wBull : .wBear)
            }
            if sym.hasAISignal {
                Circle().fill(Color.wAccent).frame(width: 5, height: 5)
                    .shadow(color: .wAccent, radius: 3)
            } else if sym.hasAlertSignal {
                Circle().fill(Color.wBear).frame(width: 5, height: 5)
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.wBg)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color.wLine, lineWidth: 1)
                )
        )
        .onTapGesture {
            app.selectedSymbol = sym
            app.showSymbolDetail = true
        }
    }

    private func formatPct(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", v))%"
    }
}

// MARK: - Minor signal card (with inline sparkline)

struct MinorSignalCard: View {
    let signal: Signal

    var body: some View {
        HStack(spacing: 12) {
            SymbolAvatar(logo: signal.symbol.logo, size: 32)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(signal.title)
                        .font(.system(size: 14, weight: .bold))
                    Tag(text: signal.type.rawValue, color: signal.type.color)
                }
                Text(signal.observation)
                    .font(.system(size: 11.5))
                    .foregroundColor(.wText2)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            // 视觉证据 sparkline
            Sparkline(points: signal.chartData.points,
                      color: signal.chartData.color,
                      lineWidth: 1.5)
                .frame(width: 56, height: 28)
            VStack(alignment: .trailing, spacing: 2) {
                Text(signal.symbol.price > 0 ? String(format: "$%.2f", signal.symbol.price) : "板块")
                    .font(.wMono(11, weight: .semibold))
                Text(formatPct(signal.symbol.change24h))
                    .font(.wMono(11, weight: .bold))
                    .foregroundColor(signal.symbol.change24h >= 0 ? .wBull : .wBear)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .overlay(
            Rectangle().fill(signal.type.color).frame(width: 3),
            alignment: .leading
        )
        .contentShape(Rectangle())
    }

    private func formatPct(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", v))%"
    }
}

#Preview {
    RootView()
}
