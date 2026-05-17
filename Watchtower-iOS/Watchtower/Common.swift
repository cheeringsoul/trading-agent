//
//  Common.swift
//  跨页面复用的小组件：PulseBar 顶部条、BottomTabBar 底部导航、
//  Agent FAB、SubTabBar 横向 sub-tab、Sparkline、ConfidenceBar 等
//

import SwiftUI

// MARK: - 顶部条 (F&G + 搜索)

struct PulseBar: View {
    @State private var searchText = ""

    var body: some View {
        HStack(spacing: 12) {
            // F&G 指数 chip
            HStack(spacing: 6) {
                Text("72")
                    .font(.wMono(13, weight: .bold))
                    .foregroundColor(.wBull)
                Text("贪婪")
                    .font(.wMono(9.5))
                    .tracking(1.5)
                    .foregroundColor(.wText3)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(Color.wBg1)
                    .overlay(Capsule().strokeBorder(Color.wLine, lineWidth: 1))
            )

            // 搜索框
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11))
                    .foregroundColor(.wText3)
                TextField("搜索 symbol / 板块 / 资讯...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .foregroundColor(.wText)
            }
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(
                Capsule().fill(Color.wBg1)
                    .overlay(Capsule().strokeBorder(Color.wLine, lineWidth: 1))
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.wBg)
    }
}

// MARK: - 底部 3-tab 自定义 navigation

struct BottomTabBar: View {
    @Binding var currentTab: MainTab

    var body: some View {
        HStack(spacing: 0) {
            tabItem(tab: .fav,   icon: "star.fill",                 label: "自选")
            tabItem(tab: .intel, icon: "eye.fill",                  label: "情报")
            tabItem(tab: .me,    icon: "person.circle.fill",        label: "我的")
        }
        .padding(.top, 8)
        .padding(.bottom, 24)
        .padding(.horizontal, 8)
        .background(
            Color.wBg.opacity(0.95)
                .overlay(
                    Rectangle().fill(Color.wLine).frame(height: 1),
                    alignment: .top
                )
        )
    }

    private func tabItem(tab: MainTab, icon: String, label: String) -> some View {
        Button(action: { currentTab = tab }) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                Text(label).font(.system(size: 10, weight: .medium))
            }
            .foregroundColor(currentTab == tab ? .wAccent : .wText3)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
            .overlay(alignment: .top) {
                if currentTab == tab {
                    Capsule()
                        .fill(Color.wAccent)
                        .frame(width: 30, height: 2)
                        .shadow(color: .wAccent, radius: 4)
                        .offset(y: -8)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Agent FAB 浮动按钮

struct AgentFAB: View {
    @EnvironmentObject var app: AppState

    var body: some View {
        Button(action: { app.showChat = true }) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.wAccent, Color(red: 0.31, green: 0.66, blue: 0.24)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 54, height: 54)
                Image(systemName: "bubble.left.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                Image(systemName: "sparkle")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.9))
                    .offset(x: 2, y: -1)
            }
            .shadow(color: WShadow.fab.color, radius: WShadow.fab.radius,
                    x: WShadow.fab.x, y: WShadow.fab.y)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 横向 sub-tab 导航

struct SubTabBar<T: Hashable>: View {
    let items: [(tab: T, label: String)]
    @Binding var selected: T

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 2) {
                ForEach(items, id: \.tab) { item in
                    Button(action: { selected = item.tab }) {
                        VStack(spacing: 0) {
                            Text(item.label)
                                .font(.system(size: 14, weight: selected == item.tab ? .semibold : .medium))
                                .foregroundColor(selected == item.tab ? .wText : .wText3)
                                .padding(.horizontal, 14)
                                .padding(.top, 10)
                                .padding(.bottom, 10)
                            Rectangle()
                                .fill(selected == item.tab ? Color.wAccent : Color.clear)
                                .frame(height: 2)
                                .shadow(color: selected == item.tab ? .wAccent : .clear, radius: 3)
                                .padding(.horizontal, 14)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .background(
            Rectangle().fill(Color.wLine)
                .frame(height: 1)
                .opacity(0.6),
            alignment: .bottom
        )
    }
}

// MARK: - Sparkline (Path 版本，性能够用)

struct Sparkline: View {
    let points: [Double]    // 期望 0-1 范围或自动 normalize
    let color: Color
    var lineWidth: CGFloat = 1.5
    var smooth: Bool = false

    var body: some View {
        GeometryReader { geo in
            Path { path in
                guard points.count >= 2 else { return }
                let minV = points.min() ?? 0
                let maxV = points.max() ?? 1
                let range = max(maxV - minV, 0.0001)
                let step = geo.size.width / CGFloat(points.count - 1)
                for (i, v) in points.enumerated() {
                    let x = CGFloat(i) * step
                    // y = 翻转（值大在上面），加内边距让线不贴边
                    let normalized = (v - minV) / range
                    let y = geo.size.height * (1 - normalized * 0.85) - geo.size.height * 0.075
                    if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
            }
            .stroke(color, style: .init(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
    }
}

// MARK: - Confidence Bar (5 个点)

struct ConfidenceBar: View {
    let level: Int  // 0-5

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { i in
                Circle()
                    .fill(i < level ? Color.wAccent : Color.wLine2)
                    .frame(width: 4, height: 4)
            }
        }
    }
}

// MARK: - Symbol Logo Avatar

struct SymbolAvatar: View {
    let logo: SymbolLogo
    var size: CGFloat = 32

    var body: some View {
        Circle()
            .fill(LinearGradient(colors: logo.gradient,
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay(
                Text(logo.text)
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundColor(.white)
            )
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    var more: String? = nil
    var moreAction: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.wText3)
                .tracking(0.2)
            Spacer()
            if let more, let moreAction {
                Button(action: moreAction) {
                    Text(more)
                        .font(.system(size: 11))
                        .foregroundColor(.wText3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Tag / Pill

struct Tag: View {
    let text: String
    var color: Color = .wText3
    var bg: Color? = nil

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .tracking(0.5)
            .foregroundColor(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(bg ?? color.opacity(0.12))
            )
    }
}
