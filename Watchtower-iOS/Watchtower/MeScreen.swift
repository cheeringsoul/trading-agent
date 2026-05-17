//
//  MeScreen.swift
//  我的页 — section 容器统一边框，内部 row 紧贴 + divider 分隔，减少 padding
//

import SwiftUI

struct MeScreen: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                profileCard
                planCard

                section(title: "交易所 API") {
                    apiRow(name: "Binance", letter: "B",
                           statusText: "已连接 · 读取 + 现货交易",
                           keyHint: "Key: ••••••••wH3x",
                           statusColor: .wBull,
                           logoColors: [Color(red: 0.95, green: 0.73, blue: 0.18), Color(red: 0.85, green: 0.63, blue: 0.09)])
                    divider
                    apiRowEmpty()
                }

                section(title: "AI 模型 API") {
                    apiRow(name: "Anthropic Claude", letter: "✦",
                           statusText: "已连接 · claude-opus-4-6",
                           keyHint: "本月用量 $12.40 / $50 限额",
                           statusColor: .wBull,
                           logoColors: [.wAccent, Color(red: 0.31, green: 0.66, blue: 0.24)])
                }

                section(title: "Agent 偏好") {
                    prefRow(title: "风险偏好", desc: "影响仓位建议的激进程度",
                            seg: ["保守", "平衡", "激进"], activeIdx: 1)
                    divider
                    prefRow(title: "操作权限", desc: "不在线时 Agent 能做什么",
                            seg: ["只建议", "小额自动", "全权"], activeIdx: 0)
                    divider
                    toggleRow(title: "自动止损", desc: "触发止损条件时立即执行", on: true)
                    divider
                    toggleRow(title: "自动止盈", desc: "达到目标价自动落袋", on: false)
                }

                section(title: "通知") {
                    toggleRow(title: "异动推送", desc: nil, on: true)
                    divider
                    toggleRow(title: "价格提醒", desc: nil, on: true)
                    divider
                    toggleRow(title: "资讯通知", desc: nil, on: false)
                }

                section(title: "其他") {
                    linkRow(text: "关于 Watchtower", danger: false)
                    divider
                    linkRow(text: "使用帮助", danger: false)
                    divider
                    linkRow(text: "退出登录", danger: true)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - 通用包装

    private var divider: some View {
        Rectangle().fill(Color.wLine).frame(height: 0.5)
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.wText3)
                .padding(.leading, 4)
                .padding(.top, 2)
            VStack(spacing: 0) {
                content()
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.wBg1)
                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wLine, lineWidth: 1))
            )
        }
    }

    // MARK: - Profile / Plan

    private var profileCard: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(LinearGradient(colors: [.wAccent, .wInfo], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 48, height: 48)
                .overlay(Text("i").font(.system(size: 22, weight: .bold)).foregroundColor(.white))
            VStack(alignment: .leading, spacing: 2) {
                Text("icheer").font(.system(size: 15, weight: .bold))
                Text("icheeringsoul@gmail.com").font(.wMono(11.5)).foregroundColor(.wText3)
            }
            Spacer()
            Image(systemName: "gearshape.fill")
                .font(.system(size: 16))
                .foregroundColor(.wText2)
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.wBg1)
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wLine, lineWidth: 1))
        )
    }

    private var planCard: some View {
        HStack(spacing: 12) {
            Text("PRO")
                .font(.system(size: 11, weight: .heavy))
                .tracking(0.6)
                .foregroundColor(.white)
                .padding(.horizontal, 10).padding(.vertical, 3)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.wAccent))
            VStack(alignment: .leading, spacing: 2) {
                Text("Watchtower Pro 订阅中").font(.system(size: 13, weight: .semibold))
                Text("下次续费 2026-06-15 · $19/月").font(.wMono(11)).foregroundColor(.wText3)
            }
            Spacer()
            Button("管理") {}
                .font(.system(size: 12))
                .foregroundColor(.wText)
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.wLine, lineWidth: 1))
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(colors: [.wAccent.opacity(0.10), .wInfo.opacity(0.04)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wAccent.opacity(0.22), lineWidth: 1))
        )
    }

    // MARK: - Row 组件 (无独立背景, 靠 section 容器统一)

    private func apiRow(name: String, letter: String, statusText: String, keyHint: String,
                        statusColor: Color, logoColors: [Color]) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(LinearGradient(colors: logoColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 36, height: 36)
                .overlay(Text(letter).font(.system(size: 14, weight: .bold)).foregroundColor(.white))
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.system(size: 14, weight: .bold))
                HStack(spacing: 5) {
                    Circle().fill(statusColor).frame(width: 6, height: 6).shadow(color: statusColor, radius: 3)
                    Text(statusText).font(.wMono(11)).foregroundColor(.wText3)
                }
                Text(keyHint).font(.wMono(11)).foregroundColor(.wText3)
            }
            Spacer()
            Button("管理") {}
                .font(.system(size: 12))
                .foregroundColor(.wText)
                .padding(.horizontal, 10).padding(.vertical, 7)
                .background(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.wLine, lineWidth: 1))
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private func apiRowEmpty() -> some View {
        HStack(spacing: 12) {
            Text("+")
                .font(.system(size: 20))
                .foregroundColor(.wText3)
                .frame(width: 36, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Color.wLine2, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                )
            VStack(alignment: .leading, spacing: 3) {
                Text("添加交易所").font(.system(size: 14, weight: .bold)).foregroundColor(.wText3)
                Text("Bybit · OKX · Coinbase · Bitget").font(.wMono(11)).foregroundColor(.wText3)
            }
            Spacer()
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private func prefRow(title: String, desc: String, seg: [String], activeIdx: Int) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13.5, weight: .semibold))
                Text(desc).font(.system(size: 11)).foregroundColor(.wText3)
            }
            Spacer()
            HStack(spacing: 0) {
                ForEach(Array(seg.enumerated()), id: \.offset) { i, s in
                    Text(s)
                        .font(.system(size: 11.5, weight: i == activeIdx ? .bold : .regular))
                        .foregroundColor(i == activeIdx ? .wText : .wText3)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 5)
                                .fill(i == activeIdx ? Color.wBg : Color.clear)
                                .shadow(color: i == activeIdx ? .black.opacity(0.06) : .clear, radius: 2)
                        )
                }
            }
            .padding(2)
            .background(RoundedRectangle(cornerRadius: 7).fill(Color.wBg2))
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private func toggleRow(title: String, desc: String?, on: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: desc == nil ? 14 : 13.5, weight: desc == nil ? .medium : .semibold))
                if let desc {
                    Text(desc).font(.system(size: 11)).foregroundColor(.wText3)
                }
            }
            Spacer()
            Toggle("", isOn: .constant(on))
                .toggleStyle(.switch)
                .tint(.wAccent)
                .labelsHidden()
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private func linkRow(text: String, danger: Bool) -> some View {
        Button(action: {}) {
            HStack {
                Text(text)
                    .font(.system(size: 14))
                    .foregroundColor(danger ? .wBear : .wText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.wText3)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 12).padding(.vertical, 12)
    }
}
