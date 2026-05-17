//
//  TradePage.swift
//  交易页 — 两列 (左盘口 / 右表单) + Agent 风控提醒
//

import SwiftUI

struct TradePage: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var app: AppState
    let symbol: CryptoSymbol
    @Binding var side: PositionSide

    @State private var orderType: String = "限价单"
    @State private var price: String = "184.30"
    @State private var amount: String = ""
    @State private var pctIndex: Int = 0     // 钻石滑块 0-4

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left")
                        .foregroundColor(.wText)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.wBg2).overlay(Circle().strokeBorder(Color.wLine, lineWidth: 1)))
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(Color.wBg.overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .bottom))

            // 交易对 header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(symbol.pair).font(.system(size: 16, weight: .bold))
                        Image(systemName: "chevron.down").font(.system(size: 10)).foregroundColor(.wText3)
                    }
                    Text("\(side == .long ? "买入" : "卖出") · +8.40%").font(.wMono(11)).foregroundColor(.wBull)
                }
                Spacer()
            }
            .padding(.horizontal, 16).padding(.vertical, 10)

            // 两列布局
            HStack(alignment: .top, spacing: 12) {
                orderBookCol
                orderFormCol
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)

            Spacer(minLength: 0)

            // 底部 tabs
            HStack(spacing: 18) {
                Text("当前委托 (0)").font(.system(size: 13, weight: .bold)).foregroundColor(.wText)
                    .overlay(Rectangle().fill(Color.wWarn).frame(height: 2).offset(y: 8), alignment: .bottom)
                Text("持有币种 (5)").font(.system(size: 13)).foregroundColor(.wText3)
                Text("交易机器人").font(.system(size: 13)).foregroundColor(.wText3)
                Spacer()
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .background(Color.wBg.overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .top))

            // AI Agent 提示
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "sparkles").foregroundColor(.wAccent)
                    .frame(width: 22, height: 22)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Color.wAccent.opacity(0.2)))
                (Text("Agent 提示：").fontWeight(.bold) +
                 Text("建议 $179 止损（−2.9%）。波动偏高，分 2-3 批进场。"))
                    .font(.system(size: 12)).foregroundColor(.wText).lineSpacing(2)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(colors: [.wAccent.opacity(0.08), .wInfo.opacity(0.04)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wAccent.opacity(0.22), lineWidth: 1))
            )
            .padding(.horizontal, 14)
            .padding(.bottom, 22)
        }
        .background(Color.wBg.ignoresSafeArea())
    }

    // MARK: - 左列 盘口

    private var orderBookCol: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("杠杆").font(.system(size: 11)).foregroundColor(.wText2)
                Toggle("", isOn: .constant(false))
                    .toggleStyle(.switch).tint(.wAccent).labelsHidden().scaleEffect(0.7).frame(width: 30)
            }
            .padding(.bottom, 4)

            HStack {
                Text("价格(USDT)").font(.wMono(9.5)).foregroundColor(.wText3)
                Spacer()
                Text("数量(SOL)").font(.wMono(9.5)).foregroundColor(.wText3)
            }
            .padding(.bottom, 4)

            // 卖盘 (从高到低)
            obRow(184.85, 128.4, depth: 0.78, isAsk: true)
            obRow(184.72, 86.1,  depth: 0.55, isAsk: true)
            obRow(184.58, 204.2, depth: 0.92, isAsk: true)
            obRow(184.45, 52.7,  depth: 0.40, isAsk: true)
            obRow(184.38, 110.5, depth: 0.65, isAsk: true)
            obRow(184.35, 88.2,  depth: 0.50, isAsk: true)

            // 中间大价
            VStack(spacing: 0) {
                Text("184.32").font(.wMono(20, weight: .bold))
                Text("≈ $184.32").font(.wMono(10)).foregroundColor(.wText3)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)

            obRow(184.28, 142.8, depth: 0.80, isAsk: false)
            obRow(184.15, 78.3,  depth: 0.50, isAsk: false)
            obRow(184.02, 218.9, depth: 0.95, isAsk: false)
            obRow(183.88, 65.4,  depth: 0.45, isAsk: false)
            obRow(183.75, 104.1, depth: 0.65, isAsk: false)

            // 买卖比
            HStack(spacing: 6) {
                Text("51.75%").font(.wMono(10, weight: .bold)).foregroundColor(.wBull)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.wBear.opacity(0.3)).frame(height: 3)
                    GeometryReader { geo in
                        Capsule().fill(Color.wBull).frame(width: geo.size.width * 0.5175, height: 3)
                    }
                    .frame(height: 3)
                }
                Text("48.25%").font(.wMono(10, weight: .bold)).foregroundColor(.wBear)
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
    }

    private func obRow(_ px: Double, _ sz: Double, depth: Double, isAsk: Bool) -> some View {
        ZStack {
            GeometryReader { geo in
                Rectangle()
                    .fill((isAsk ? Color.wBear : Color.wBull).opacity(0.10))
                    .frame(width: geo.size.width * depth)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            HStack {
                Text(String(format: "%.2f", px))
                    .font(.wMono(11, weight: .semibold))
                    .foregroundColor(isAsk ? .wBear : .wBull)
                Spacer()
                Text(sz >= 1000 ? "\(Int(sz / 1000))K" : String(format: "%.1f", sz))
                    .font(.wMono(11)).foregroundColor(.wText)
            }
        }
        .frame(height: 16)
        .padding(.vertical, 1)
    }

    // MARK: - 右列 订单表单

    private var orderFormCol: some View {
        VStack(spacing: 8) {
            // 买卖 toggle
            HStack(spacing: 6) {
                buySellBtn(.long, label: "买入")
                buySellBtn(.short, label: "卖出")
            }

            // 限价单 dropdown
            HStack {
                Image(systemName: "info.circle").foregroundColor(.wText3).font(.system(size: 12))
                Text(orderType).font(.system(size: 12, weight: .semibold)).frame(maxWidth: .infinity)
                Image(systemName: "chevron.down").foregroundColor(.wText3).font(.system(size: 10))
            }
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8).fill(Color.wBg2)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.wLine, lineWidth: 1))
            )

            priceField
            amountField
            diamondSlider

            // 成交金额
            Text("成交金额 (USDT)")
                .font(.system(size: 12)).foregroundColor(.wText3)
                .frame(maxWidth: .infinity)
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 8).fill(Color.wBg2)
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.wLine, lineWidth: 1))
                )

            // 余额
            VStack(alignment: .leading, spacing: 3) {
                balanceRow("可用 ▾", "14,420.32 USDT", trailing: "+")
                balanceRow("可买",   "78.21 SOL")
                balanceRow("预估手续费", "−− SOL")
            }
            .font(.wMono(11))
            .padding(.top, 4)

            // Submit
            Button(action: {}) {
                Text("\(side == .long ? "买入" : "卖出") SOL")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white).frame(maxWidth: .infinity).padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 10).fill(side.color))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
    }

    private func buySellBtn(_ s: PositionSide, label: String) -> some View {
        Button(action: { side = s }) {
            Text(label).font(.system(size: 14, weight: .bold))
                .foregroundColor(side == s ? .white : .wText3)
                .frame(maxWidth: .infinity).padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(side == s ? s.color : Color.wBg2)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(side == s ? s.color : Color.wLine, lineWidth: 1)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private var priceField: some View {
        HStack(spacing: 6) {
            Button("−") {}.font(.system(size: 14, weight: .semibold)).foregroundColor(.wText2)
                .frame(width: 22, height: 22)
            VStack(spacing: 0) {
                Text("价格 (USDT)").font(.system(size: 10)).foregroundColor(.wText3)
                TextField("", text: $price)
                    .multilineTextAlignment(.center)
                    .font(.wMono(15, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            Button("+") {}.font(.system(size: 14, weight: .semibold)).foregroundColor(.wText2)
                .frame(width: 22, height: 22)
            Button("最优价") {}.font(.system(size: 11, weight: .semibold)).foregroundColor(.wText2)
                .padding(.horizontal, 4)
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.wBg2)
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.wLine, lineWidth: 1)))
    }

    private var amountField: some View {
        HStack(spacing: 6) {
            Button("−") {}.font(.system(size: 14, weight: .semibold)).foregroundColor(.wText2)
                .frame(width: 22, height: 22)
            VStack(spacing: 0) {
                Text("数量 (SOL)").font(.system(size: 10)).foregroundColor(.wText3)
                TextField("0.00", text: $amount)
                    .multilineTextAlignment(.center)
                    .font(.wMono(15, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            Button("+") {}.font(.system(size: 14, weight: .semibold)).foregroundColor(.wText2)
                .frame(width: 22, height: 22)
        }
        .padding(6)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.wBg2)
                        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.wLine, lineWidth: 1)))
    }

    private var diamondSlider: some View {
        HStack(spacing: 0) {
            ForEach(0..<5) { i in
                Button(action: { pctIndex = i }) {
                    Rectangle()
                        .fill(i <= pctIndex ? Color.wAccent : Color.wBg)
                        .frame(width: 10, height: 10)
                        .rotationEffect(.degrees(45))
                        .overlay(
                            Rectangle()
                                .strokeBorder(i <= pctIndex ? Color.wAccent : Color.wLine2, lineWidth: 1)
                                .frame(width: 10, height: 10)
                                .rotationEffect(.degrees(45))
                        )
                }
                .buttonStyle(.plain)
                if i < 4 {
                    Rectangle().fill(Color.wLine).frame(height: 1)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
    }

    private func balanceRow(_ label: String, _ value: String, trailing: String? = nil) -> some View {
        HStack {
            Text(label).foregroundColor(.wText3)
            Spacer()
            Text(value).foregroundColor(.wText).fontWeight(.semibold)
            if let trailing {
                Text(trailing).font(.system(size: 10, weight: .heavy))
                    .foregroundColor(.white)
                    .frame(width: 14, height: 14)
                    .background(Circle().fill(Color.wWarn))
            }
        }
    }
}
