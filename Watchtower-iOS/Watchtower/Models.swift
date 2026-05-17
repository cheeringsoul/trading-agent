//
//  Models.swift
//  数据模型 + 枚举。所有 view 用这些类型，方便后续接真实 API 替换 mock。
//

import Foundation
import SwiftUI

// MARK: - Symbol

struct CryptoSymbol: Identifiable {
    let id = UUID()
    let ticker: String        // BTC, ETH, SOL...
    let pair: String          // BTC/USDT
    let name: String          // Bitcoin
    let price: Double
    let change24h: Double     // -5.1 means -5.1%
    let volume24hUSD: Double  // in USD
    let logo: SymbolLogo
    var hasAISignal: Bool = false
    var hasAlertSignal: Bool = false
}

struct SymbolLogo {
    let text: String          // 显示在圆圈里的文字 / emoji
    let gradient: [Color]     // 渐变色 (从浅到深)
}

// MARK: - 走势聚类 (Cluster) — Pulse Ring 节点

struct PriceCluster: Identifiable {
    let id = UUID()
    let name: String          // 领涨群 / 强反弹 / 稳健群 / 跟随 / 落后
    let avgChange: Double     // +14.0 means +14%
    let symbols: [String]     // ["WIF", "PEPE", "BONK", "MOG"]
    let color: Color          // 节点颜色
    let radius: Double        // 距 BTC 中心的距离 (px) — 由 avgChange 推导
    let size: Double          // 节点大小 (px) — 由活跃度推导
    let angle: Double         // 角度 (度，0 = 顶部)
}

// MARK: - 异动信号 (Signal)

enum SignalType: String {
    case momentum  = "动量"
    case reversal  = "反转"
    case sector    = "轮动"
    case volume    = "量能"
    case structure = "结构"

    var color: Color {
        switch self {
        case .momentum:  return .wBull
        case .reversal:  return .wBear
        case .sector:    return .wInfo
        case .volume:    return .wWarn
        case .structure: return .wViolet
        }
    }
}

struct Signal: Identifiable {
    let id = UUID()
    let symbol: CryptoSymbol
    let type: SignalType
    let title: String
    let observation: String
    let timeAgo: String
    let confidence: Int        // 0-5
    let chartData: SparklineData
}

struct SparklineData {
    let points: [Double]       // 归一化 0-1 的数据点
    let color: Color
}

// MARK: - 持仓 (Position)

enum PositionSide: String {
    case long  = "多"
    case short = "空"

    var color: Color { self == .long ? .wBull : .wBear }
}

enum AgentAction {
    case hold        // 建议持有
    case takeProfit  // 建议止盈
    case stopLoss    // 建议止损
    case scaleIn     // 建议加仓

    var label: String {
        switch self {
        case .hold:       return "建议持有"
        case .takeProfit: return "建议止盈"
        case .stopLoss:   return "建议止损"
        case .scaleIn:    return "可考虑加仓"
        }
    }

    var color: Color {
        switch self {
        case .hold, .scaleIn: return .wBull
        case .takeProfit:     return .wWarn
        case .stopLoss:       return .wBear
        }
    }
}

struct Position: Identifiable {
    let id = UUID()
    let symbol: CryptoSymbol
    let side: PositionSide
    let size: String          // "5.4 SOL"
    let entryPrice: Double
    let markPrice: Double
    let leverage: Int
    let margin: Double
    let liqPrice: Double
    let stopLoss: Double?
    let pnl: Double           // USD
    let pnlPercent: Double
    let verdict: AgentAction
    let verdictReason: String
}

// MARK: - 市场态势 (Regime)

enum RegimeType {
    case riskOn       // 风险偏好回升
    case riskOff      // 风险收缩
    case neutral      // 横盘
    case shortReversal // 短期反转

    var label: String {
        switch self {
        case .riskOn:         return "风险扩张"
        case .riskOff:        return "风险收缩"
        case .neutral:        return "市场横盘"
        case .shortReversal:  return "短期反弹"
        }
    }

    var color: Color {
        switch self {
        case .riskOn, .shortReversal: return .wAccent
        case .riskOff:                return .wBear
        case .neutral:                return .wText2
        }
    }
}

struct RegimeState {
    let type: RegimeType
    let confidence: Int        // 0-100
    let headline: String       // "山寨领涨，风险偏好回升"
    let summary: String        // 一段话解读
    let clusters: [PriceCluster]
    let btcChange: Double      // BTC 自身变化（中心节点）
    let watchSignals: [WatchSignal]
}

struct WatchSignal: Identifiable {
    let id = UUID()
    let level: WatchLevel
    let trigger: String        // "BTC 跟上、突破 $108,000"
    let consequence: String    // "→ 确认反转，可以追风险"
}

enum WatchLevel {
    case ok    // 绿色 — 确认信号
    case warn  // 黄色 — 矛盾信号
    case bear  // 红色 — 失败信号

    var color: Color {
        switch self {
        case .ok:   return .wBull
        case .warn: return .wWarn
        case .bear: return .wBear
        }
    }
}

// MARK: - K 线 candle

struct Candle: Identifiable {
    let id = UUID()
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
    let timestamp: Date

    var isBull: Bool { close >= open }
    var color: Color { isBull ? .wBull : .wBear }
}

// MARK: - 订单 (Order book / Trade)

struct OrderBookRow: Identifiable {
    let id = UUID()
    let price: Double
    let size: Double
    let depth: Double   // 0-1 用于深度条
}

struct RecentTrade: Identifiable {
    let id = UUID()
    let price: Double
    let size: Double
    let timestamp: String   // "14:23:18"
    let isBuy: Bool
}

// MARK: - 新闻 (News)

enum NewsCategory: String {
    case etf       = "ETF"
    case listing   = "上币"
    case macro     = "宏观"
    case regulation = "监管"
    case hack      = "黑客"

    var color: Color {
        switch self {
        case .etf:        return .wBull
        case .listing:    return .wAccent
        case .macro:      return .wInfo
        case .regulation: return .wWarn
        case .hack:       return .wBear
        }
    }
}

struct NewsItem: Identifiable {
    let id = UUID()
    let category: NewsCategory
    let source: String
    let timeAgo: String
    let title: String
    let aiImpact: String
    let affectedSymbols: [String]
}
