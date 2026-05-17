//
//  NewsView.swift
//  资讯 sub-tab — 紧凑列表，无独立卡片框
//

import SwiftUI

struct NewsView: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(MockData.news.enumerated()), id: \.element.id) { i, item in
                NewsCard(item: item)
                if i < MockData.news.count - 1 {
                    Rectangle().fill(Color.wLine).frame(height: 0.5)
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

struct NewsCard: View {
    let item: NewsItem

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Text(item.category.rawValue.uppercased())
                    .font(.wMono(10, weight: .heavy))
                    .tracking(0.5)
                    .foregroundColor(item.category.color)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(RoundedRectangle(cornerRadius: 5).fill(item.category.color.opacity(0.12)))
                Text("\(item.source) · \(item.timeAgo)")
                    .font(.wMono(11)).foregroundColor(.wText3)
                Spacer()
            }

            Text(item.title)
                .font(.system(size: 14.5, weight: .semibold))
                .lineSpacing(2)

            Text(item.aiImpact)
                .font(.system(size: 12.5)).foregroundColor(.wText2).lineSpacing(2)

            HStack(spacing: 5) {
                ForEach(item.affectedSymbols, id: \.self) { s in
                    Text(s)
                        .font(.wMono(11, weight: .semibold))
                        .foregroundColor(.wText2)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Color.wBg2))
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
