//
//  Theme.swift
//  设计令牌 — 颜色 / 字体 / 阴影。所有 magic value 在这里集中。
//

import SwiftUI

extension Color {
    // 背景层级
    static let wBg     = Color(red: 0.965, green: 0.973, blue: 0.953) // #f6f8f3 — body
    static let wBg1    = Color.white                                   // 卡片
    static let wBg2    = Color(red: 0.933, green: 0.953, blue: 0.910) // #eef3e8 — chip 背景
    static let wBg3    = Color(red: 0.882, green: 0.910, blue: 0.851) // #e1e8d9

    // 文本层级
    static let wText   = Color(red: 0.086, green: 0.102, blue: 0.075) // #161a13 — primary
    static let wText2  = Color(red: 0.322, green: 0.353, blue: 0.298) // #525a4c — secondary
    static let wText3  = Color(red: 0.541, green: 0.569, blue: 0.506) // #8a9181 — tertiary

    // 描边
    static let wLine   = Color(red: 0.890, green: 0.910, blue: 0.859) // #e3e8db
    static let wLine2  = Color(red: 0.808, green: 0.835, blue: 0.761) // #ced5c2

    // 语义颜色
    static let wAccent = Color(red: 0.431, green: 0.800, blue: 0.329) // #6ECC54 — 莱姆主色 (AI / 品牌)
    static let wBull   = Color(red: 0.180, green: 0.627, blue: 0.263) // #2ea043 — 上涨
    static let wBear   = Color(red: 0.898, green: 0.282, blue: 0.302) // #e5484d — 下跌
    static let wWarn   = Color(red: 0.851, green: 0.549, blue: 0.063) // #d98c10 — 警告 / 黄色高亮
    static let wInfo   = Color(red: 0.145, green: 0.388, blue: 0.922) // #2563eb — 信息蓝
    static let wViolet = Color(red: 0.486, green: 0.227, blue: 0.929) // #7c3aed
}

extension Font {
    // 普通 sans-serif
    static func wTitle(_ size: CGFloat = 22) -> Font { .system(size: size, weight: .bold, design: .default) }
    static func wHeader(_ size: CGFloat = 16) -> Font { .system(size: size, weight: .semibold, design: .default) }
    static func wBody(_ size: CGFloat = 14) -> Font { .system(size: size, weight: .regular, design: .default) }
    static func wSmall(_ size: CGFloat = 11) -> Font { .system(size: size, weight: .regular, design: .default) }

    // 等宽 — 价格 / 百分比 / 时间戳
    static func wMono(_ size: CGFloat = 12, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// 阴影预设
struct WShadow {
    static let card = (color: Color.black.opacity(0.04), radius: 6.0, x: 0.0, y: 2.0)
    static let elevated = (color: Color.black.opacity(0.08), radius: 12.0, x: 0.0, y: 4.0)
    static let fab = (color: Color.wAccent.opacity(0.4), radius: 24.0, x: 0.0, y: 8.0)
}

// 复用的 view modifier
struct CardStyle: ViewModifier {
    var padding: CGFloat = 14
    var radius: CGFloat = 14
    var background: Color = .wBg1
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius)
                    .fill(background)
                    .overlay(
                        RoundedRectangle(cornerRadius: radius)
                            .strokeBorder(Color.wLine, lineWidth: 1)
                    )
            )
    }
}

extension View {
    func cardStyle(padding: CGFloat = 14, radius: CGFloat = 14, background: Color = .wBg1) -> some View {
        modifier(CardStyle(padding: padding, radius: radius, background: background))
    }
}
