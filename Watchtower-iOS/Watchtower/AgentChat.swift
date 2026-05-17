//
//  AgentChat.swift
//  Agent 全屏聊天 — 用户和 AI 对话，AI 可以 inline 嵌入卡片/快捷回复
//

import SwiftUI

struct AgentChat: View {
    @Environment(\.dismiss) private var dismiss
    @State private var input: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 12) {
                Button(action: { dismiss() }) {
                    Image(systemName: "arrow.left").foregroundColor(.wText)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.wBg2).overlay(Circle().strokeBorder(Color.wLine, lineWidth: 1)))
                }
                .buttonStyle(.plain)

                Circle()
                    .fill(LinearGradient(colors: [.wAccent, .wInfo], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 36, height: 36)
                    .overlay(Image(systemName: "sparkles").foregroundColor(.white).font(.system(size: 14)))
                VStack(alignment: .leading, spacing: 1) {
                    Text("Watchtower Agent").font(.system(size: 15, weight: .bold))
                    HStack(spacing: 5) {
                        Circle().fill(Color.wBull).frame(width: 6, height: 6)
                        Text("在线 · 监测中").font(.wMono(10)).foregroundColor(.wBull)
                    }
                }
                Spacer()
                Image(systemName: "gearshape.fill").foregroundColor(.wText3)
            }
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(Color.wBg.overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .bottom))

            // 消息流
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    agentMsg(
                        "你好 icheer，欢迎回来。\n\n当前市场处于 **风险偏好回升** 阶段 — L1 集群（SOL、TON、APT）同步突破，CPI 数据低于预期推升整体多头。\n\n想从哪里看起？",
                        chips: ["查看 SOL 详情", "L1 集群健康度", "今日重点资讯"]
                    )
                    userMsg("帮我设置一个 SOL 跌破 $180 提醒")
                    agentMsg(
                        "已设置 ✓ SOL 跌破 $180 我会立刻推送。\n\n顺便提醒：SOL 现在和另外 4 个 L1 走势高度同步。比起单监测 SOL，**整体集群跌破均线** 是更早的风险信号。要不要建一个？",
                        chips: ["好，建一个", "不用，先这样"],
                        embed: AnyView(embedCard)
                    )
                }
                .padding(14)
            }

            // 输入条
            HStack(spacing: 8) {
                TextField("问我任何关于市场的事...", text: $input)
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(
                        Capsule().fill(Color.wBg2)
                            .overlay(Capsule().strokeBorder(Color.wLine, lineWidth: 1))
                    )
                Button(action: {}) {
                    Image(systemName: "arrow.up")
                        .foregroundColor(.white).font(.system(size: 16, weight: .semibold))
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Color.wAccent))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12).padding(.top, 10).padding(.bottom, 22)
            .background(Color.wBg.overlay(Rectangle().fill(Color.wLine).frame(height: 1), alignment: .top))
        }
        .background(Color.wBg.ignoresSafeArea())
    }

    private func agentMsg(_ text: String, chips: [String] = [], embed: AnyView? = nil) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                Text(.init(text))   // 支持 markdown 粗体
                    .font(.system(size: 14)).foregroundColor(.wText).lineSpacing(2)
                if let embed { embed }
                if !chips.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(chips, id: \.self) { c in quickChip(c) }
                    }
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.wBg1)
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.wLine, lineWidth: 1))
            )
            .clipShape(.rect(topLeadingRadius: 16, bottomLeadingRadius: 4, bottomTrailingRadius: 16, topTrailingRadius: 16))
            Spacer(minLength: 40)
        }
    }

    private func userMsg(_ text: String) -> some View {
        HStack {
            Spacer(minLength: 40)
            Text(text)
                .font(.system(size: 14)).foregroundColor(.white)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 16, bottomLeadingRadius: 16,
                        bottomTrailingRadius: 4, topTrailingRadius: 16
                    ).fill(Color.wAccent)
                )
        }
    }

    private func quickChip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundColor(.wAccent)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(
                Capsule().fill(Color.wAccent.opacity(0.06))
                    .overlay(Capsule().strokeBorder(Color.wAccent.opacity(0.4), lineWidth: 1))
            )
    }

    private var embedCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("L1 集群健康度").font(.system(size: 13, weight: .bold))
                Spacer()
                Text("+5.6% 均值").font(.wMono(12, weight: .bold)).foregroundColor(.wBull)
            }
            HStack {
                Text("包含").foregroundColor(.wText3)
                Spacer()
                Text("SOL · TON · APT · SUI · SEI").foregroundColor(.wText).fontWeight(.semibold)
            }
            .font(.wMono(11))
            HStack {
                Text("相关性").foregroundColor(.wText3)
                Spacer()
                Text("0.87 · 30d").foregroundColor(.wText).fontWeight(.semibold)
            }
            .font(.wMono(11))
            HStack {
                Text("触发条件").foregroundColor(.wText3)
                Spacer()
                Text("集群均线下穿 24h MA").foregroundColor(.wText).fontWeight(.semibold)
            }
            .font(.wMono(11))
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.wBg)
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.wLine, lineWidth: 1))
        )
    }
}
