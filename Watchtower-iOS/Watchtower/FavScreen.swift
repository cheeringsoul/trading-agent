//
//  FavScreen.swift
//  自选页 — 顶部 toggle 切换 自选 / 持仓
//

import SwiftUI

enum FavSubTab { case watch, hold }

struct FavScreen: View {
    @EnvironmentObject var app: AppState
    @State private var sub: FavSubTab = .watch

    var body: some View {
        VStack(spacing: 0) {
            // Toggle subtab
            HStack(spacing: 0) {
                tabBtn(.watch, label: "自选", badge: nil)
                tabBtn(.hold,  label: "持仓", badge: "(\(MockData.positions.count))")
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .background(
                Rectangle().fill(Color.wLine).frame(height: 1).opacity(0.6),
                alignment: .bottom
            )

            ScrollView {
                Group {
                    if sub == .watch {
                        WatchListContent()
                    } else {
                        PositionsContent()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)
                .padding(.bottom, 110)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func tabBtn(_ tab: FavSubTab, label: String, badge: String?) -> some View {
        Button(action: { sub = tab }) {
            HStack(spacing: 3) {
                Text(label)
                    .font(.system(size: 14, weight: sub == tab ? .bold : .medium))
                    .foregroundColor(sub == tab ? .wText : .wText3)
                if let badge {
                    Text(badge).font(.system(size: 11)).foregroundColor(.wText3)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 12)
            .overlay(alignment: .bottom) {
                Rectangle().fill(sub == tab ? Color.wAccent : Color.clear)
                    .frame(height: 2)
                    .shadow(color: sub == tab ? .wAccent : .clear, radius: 4)
                    .padding(.horizontal, 14)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 自选列表内容

struct WatchListContent: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        VStack(spacing: 8) {
            // Sort row
            HStack(spacing: 14) {
                sortChip("名称", active: true)
                sortChip("价格", active: false)
                sortChip("涨跌", active: false)
                sortChip("成交额", active: false)
                Spacer()
            }
            .padding(.vertical, 4)

            // 紧凑列表 — 行紧贴，divider 分隔
            VStack(spacing: 0) {
                ForEach(Array(MockData.watchlist.enumerated()), id: \.element.id) { i, sym in
                    Button {
                        app.selectedSymbol = sym
                        app.showChartPage = true   // 自选直接进 K 线
                    } label: {
                        favRow(sym)
                    }
                    .buttonStyle(.plain)

                    if i < MockData.watchlist.count - 1 {
                        Rectangle()
                            .fill(Color.wLine)
                            .frame(height: 0.5)
                            .padding(.leading, 56)  // 跟头像右侧对齐
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.wBg1)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wLine, lineWidth: 1)
                    )
            )
        }
    }

    private func sortChip(_ text: String, active: Bool) -> some View {
        Text(text)
            .font(.system(size: 12, weight: active ? .semibold : .regular))
            .foregroundColor(active ? .wText : .wText3)
    }

    private func favRow(_ sym: CryptoSymbol) -> some View {
        HStack(spacing: 12) {
            SymbolAvatar(logo: sym.logo, size: 32)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(sym.pair).font(.system(size: 14, weight: .bold))
                    if sym.hasAISignal {
                        Circle().fill(Color.wAccent).frame(width: 6, height: 6)
                            .shadow(color: .wAccent, radius: 3)
                    } else if sym.hasAlertSignal {
                        Circle().fill(Color.wBear).frame(width: 6, height: 6)
                    }
                }
                Text("24h 成交 \(formatVol(sym.volume24hUSD))")
                    .font(.wMono(10.5))
                    .foregroundColor(.wText3)
            }
            Spacer(minLength: 0)
            Sparkline(points: sparkPoints(for: sym), color: sym.change24h >= 0 ? .wBull : .wBear)
                .frame(width: 56, height: 28)
            VStack(alignment: .trailing, spacing: 2) {
                Text(sym.price >= 1000
                     ? "$\(Int(sym.price))"
                     : String(format: "$%.2f", sym.price))
                    .font(.wMono(14, weight: .semibold))
                Text(formatPct(sym.change24h))
                    .font(.wMono(11, weight: .bold))
                    .foregroundColor(sym.change24h >= 0 ? .wBull : .wBear)
                    .padding(.horizontal, 6).padding(.vertical, 1)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill((sym.change24h >= 0 ? Color.wBull : Color.wBear).opacity(0.12))
                    )
            }
            .frame(minWidth: 80, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .contentShape(Rectangle())  // 整行可点击，包括空白处
    }

    private func sparkPoints(for sym: CryptoSymbol) -> [Double] {
        // 根据涨跌生成示意 sparkline data
        if sym.change24h >= 5 {
            return [0.2, 0.25, 0.3, 0.4, 0.55, 0.7, 0.85, 0.95]
        } else if sym.change24h <= -3 {
            return [0.9, 0.85, 0.75, 0.65, 0.5, 0.35, 0.2, 0.1]
        } else if sym.change24h >= 0 {
            return [0.45, 0.5, 0.48, 0.52, 0.55, 0.58, 0.62, 0.65]
        } else {
            return [0.6, 0.55, 0.58, 0.52, 0.48, 0.45, 0.42, 0.4]
        }
    }

    private func formatPct(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", v))%"
    }

    private func formatVol(_ usd: Double) -> String {
        if usd >= 1_000_000_000 { return String(format: "$%.1fB", usd / 1_000_000_000) }
        if usd >= 1_000_000     { return String(format: "$%.0fM", usd / 1_000_000) }
        return String(format: "$%.0fK", usd / 1_000)
    }
}

// MARK: - 持仓列表

struct PositionsContent: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        VStack(spacing: 10) {
            // Stats
            HStack(spacing: 8) {
                statTile("总资产", value: "$24,820", sub: "USDT", valueColor: .wText)
                statTile("未实现盈亏", value: "+$485", sub: "+1.98% · 24h", valueColor: .wBull)
                statTile("持仓占比", value: "42%", sub: "余 $14,420", valueColor: .wText)
            }

            // Agent 托管 banner
            agentManageBanner

            ForEach(MockData.positions) { pos in
                PositionCard(position: pos)
            }

            agentLog
        }
    }

    private func statTile(_ label: String, value: String, sub: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.system(size: 10)).foregroundColor(.wText3)
            Text(value).font(.wMono(15, weight: .bold)).foregroundColor(valueColor)
            Text(sub).font(.wMono(10)).foregroundColor(.wText3)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 0)
    }

    private var agentManageBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 18))
                .foregroundColor(.wAccent)
                .frame(width: 34, height: 34)
                .background(Color.wAccent.opacity(0.18))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text("Agent 托管中").font(.system(size: 13, weight: .bold))
                Text("自动止损、风险提醒、仓位调整建议。所有操作可在日志查看。")
                    .font(.system(size: 11)).foregroundColor(.wText2)
            }
            Spacer()
            Toggle("", isOn: .constant(true))
                .toggleStyle(.switch)
                .tint(.wAccent)
                .labelsHidden()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient(colors: [.wAccent.opacity(0.10), .wInfo.opacity(0.04)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: 14).strokeBorder(Color.wAccent.opacity(0.22), lineWidth: 1)
                )
        )
    }

    private var agentLog: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Image(systemName: "sparkles").font(.system(size: 10)).foregroundColor(.wAccent)
                Text("AGENT 操作日志")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.6)
                    .foregroundColor(.wText3)
            }
            logRow(time: "14:25", text: "为 SOL 设置浮动止损 → $176", tag: "自动", tagColor: .wAccent)
            logRow(time: "14:18", text: "建议：ARB 建议止损（L2 集群破位）", tag: "建议", tagColor: .wInfo)
            logRow(time: "12:30", text: "建议止盈 WIF 50% — 已采纳，落袋 +$420", tag: "建议", tagColor: .wInfo)
        }
        .padding(12)
        .cardStyle(padding: 0)
        .padding(.top, 14)
    }

    private func logRow(time: String, text: String, tag: String, tagColor: Color) -> some View {
        HStack(spacing: 10) {
            Text(time).font(.wMono(11)).foregroundColor(.wText3).frame(width: 38, alignment: .leading)
            Text(text).font(.system(size: 12)).foregroundColor(.wText2)
            Spacer()
            Text(tag)
                .font(.wMono(9, weight: .bold))
                .padding(.horizontal, 6).padding(.vertical, 1)
                .background(RoundedRectangle(cornerRadius: 4).fill(tagColor.opacity(0.12)))
                .foregroundColor(tagColor)
        }
        .padding(.vertical, 6)
    }
}

// MARK: - 持仓卡

struct PositionCard: View {
    let position: Position

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Head row
            HStack(spacing: 8) {
                SymbolAvatar(logo: position.symbol.logo, size: 28)
                Text(position.symbol.pair).font(.system(size: 14, weight: .bold))
                Tag(text: position.side.rawValue, color: position.side.color)
                Tag(text: "\(position.leverage)×", color: .wText2, bg: Color.wBg2)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatPct(position.pnlPercent))
                        .font(.wMono(16, weight: .bold))
                        .foregroundColor(position.pnlPercent >= 0 ? .wBull : .wBear)
                    Text(formatAmt(position.pnl))
                        .font(.wMono(11))
                        .foregroundColor(.wText3)
                }
            }

            // Grid
            let cols = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
            LazyVGrid(columns: cols, alignment: .leading, spacing: 8) {
                grid("数量", position.size)
                grid("开仓价", String(format: "$%.4f", position.entryPrice))
                grid("标记价", String(format: "$%.4f", position.markPrice))
                grid("保证金", String(format: "$%.0f", position.margin))
                grid("强平价", String(format: "$%.3f", position.liqPrice))
                grid("止损", position.stopLoss.map { String(format: "$%.2f", $0) } ?? "未设")
            }
            .padding(.vertical, 10)
            .overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .top)
            .overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .bottom)

            // Agent verdict
            HStack(alignment: .top, spacing: 8) {
                Text(position.verdict == .stopLoss ? "!" : "✓")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(position.verdict.color)
                    .frame(width: 18, height: 18)
                    .background(RoundedRectangle(cornerRadius: 4).fill(position.verdict.color.opacity(0.2)))
                (Text(position.verdict.label).fontWeight(.bold) + Text("。" + position.verdictReason))
                    .font(.system(size: 12))
                    .foregroundColor(.wText)
                    .lineSpacing(2)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(position.verdict.color.opacity(0.06))
                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(position.verdict.color.opacity(0.25), lineWidth: 1))
            )

            // Actions
            HStack(spacing: 6) {
                actionBtn("调止损", style: .secondary)
                actionBtn("让 Agent 处理", style: position.verdict == .stopLoss ? .primary : .secondary)
                actionBtn("平仓", style: .danger)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.wBg1)
                .overlay(
                    Rectangle().fill(position.side.color).frame(width: 3),
                    alignment: .leading
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14).strokeBorder(Color.wLine, lineWidth: 1)
                )
        )
    }

    private func grid(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.system(size: 10)).foregroundColor(.wText3)
            Text(value).font(.wMono(12.5, weight: .semibold)).foregroundColor(.wText)
        }
    }

    enum BtnStyle { case primary, secondary, danger }
    private func actionBtn(_ text: String, style: BtnStyle) -> some View {
        Button(action: {}) {
            Text(text).font(.system(size: 12, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
        }
        .foregroundColor(style == .primary ? .white : (style == .danger ? .wBear : .wText))
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(style == .primary ? Color.wAccent
                      : (style == .danger ? Color.wBg : Color.wBg))
                .overlay(
                    RoundedRectangle(cornerRadius: 8).strokeBorder(
                        style == .primary ? Color.wAccent
                        : (style == .danger ? Color.wBear.opacity(0.4) : Color.wLine),
                        lineWidth: 1
                    )
                )
        )
        .buttonStyle(.plain)
    }

    private func formatPct(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.1f", v))%"
    }
    private func formatAmt(_ v: Double) -> String {
        let sign = v >= 0 ? "+" : "−"
        return "\(sign)$\(String(format: "%.2f", abs(v)))"
    }
}
