//
//  MockData.swift
//  原型用的假数据。生产时替换为真实 API 返回。
//

import SwiftUI

enum MockData {

    // 8 个自选 symbol
    static let watchlist: [CryptoSymbol] = [
        .init(ticker: "BTC", pair: "BTC/USDT", name: "Bitcoin", price: 104820, change24h: 0.3,
              volume24hUSD: 4_200_000_000,
              logo: .init(text: "₿", gradient: [Color(red: 0.97, green: 0.58, blue: 0.10), Color(red: 0.91, green: 0.48, blue: 0)])),

        .init(ticker: "ETH", pair: "ETH/USDT", name: "Ethereum", price: 4128, change24h: 2.1,
              volume24hUSD: 1_800_000_000,
              logo: .init(text: "Ξ", gradient: [Color(red: 0.39, green: 0.49, blue: 0.92), Color(red: 0.23, green: 0.36, blue: 0.84)]),
              hasAISignal: true),

        .init(ticker: "SOL", pair: "SOL/USDT", name: "Solana", price: 184.32, change24h: 8.4,
              volume24hUSD: 890_000_000,
              logo: .init(text: "SOL", gradient: [Color(red: 0.60, green: 0.27, blue: 1.0), Color(red: 0.08, green: 0.95, blue: 0.58)]),
              hasAISignal: true),

        .init(ticker: "TAO", pair: "TAO/USDT", name: "Bittensor", price: 472.10, change24h: 2.8,
              volume24hUSD: 122_000_000,
              logo: .init(text: "TAO", gradient: [Color(red: 0.29, green: 0.42, blue: 1.0), Color(red: 0.18, green: 0.30, blue: 0.84)]),
              hasAISignal: true),

        .init(ticker: "WIF", pair: "WIF/USDT", name: "dogwifhat", price: 3.42, change24h: 22.8,
              volume24hUSD: 456_000_000,
              logo: .init(text: "WIF", gradient: [Color(red: 1.0, green: 0.56, blue: 0.72), Color(red: 0.86, green: 0.35, blue: 0.55)]),
              hasAISignal: true),

        .init(ticker: "ARB", pair: "ARB/USDT", name: "Arbitrum", price: 0.728, change24h: -5.1,
              volume24hUSD: 98_000_000,
              logo: .init(text: "ARB", gradient: [Color(red: 0.18, green: 0.22, blue: 0.29), Color(red: 0.16, green: 0.63, blue: 0.94)]),
              hasAlertSignal: true),

        .init(ticker: "APT", pair: "APT/USDT", name: "Aptos", price: 11.85, change24h: 5.1,
              volume24hUSD: 87_000_000,
              logo: .init(text: "APT", gradient: [Color(red: 0.29, green: 0.42, blue: 1.0), Color(red: 0.18, green: 0.30, blue: 0.84)])),

        .init(ticker: "SUI", pair: "SUI/USDT", name: "Sui", price: 4.86, change24h: 1.2,
              volume24hUSD: 145_000_000,
              logo: .init(text: "SUI", gradient: [Color(red: 0.30, green: 0.64, blue: 1.0), Color(red: 0.10, green: 0.46, blue: 0.82)])),
    ]

    // SOL 主角的 Symbol（其他地方引用方便）
    static var sol: CryptoSymbol { watchlist[2] }
    static var arb: CryptoSymbol { watchlist[5] }
    static var eth: CryptoSymbol { watchlist[1] }

    // MARK: - Regime state (态势)

    static let regime: RegimeState = .init(
        type: .shortReversal,
        confidence: 64,
        headline: "高弹性资产领涨，风险偏好回升",
        summary: "跌得最狠的那批先反弹，BTC 反弹温和 —— 投机情绪先回来。但需要 BTC 跟上 才能确认不是死猫跳。",
        clusters: [
            // (radius, angle, size) — angle: 0 = 顶部，顺时针
            .init(name: "领涨群",  avgChange: 14.0, symbols: ["WIF", "PEPE", "BONK", "MOG"],
                  color: .wBull, radius: 115, size: 32, angle: 0),
            .init(name: "强反弹",  avgChange:  9.0, symbols: ["TAO", "GAME", "FET", "OP"],
                  color: .wBull, radius: 95,  size: 22, angle: 72),
            .init(name: "稳健群",  avgChange:  5.0, symbols: ["SOL", "ARB", "AVAX", "INJ"],
                  color: .wAccent, radius: 75, size: 18, angle: 144),
            .init(name: "跟随群",  avgChange:  2.0, symbols: ["ETH", "ADA", "LINK", "DOT"],
                  color: Color(red: 0.61, green: 0.84, blue: 0.52), radius: 60, size: 16, angle: 216),
            .init(name: "落后群",  avgChange:  0.5, symbols: ["TRX", "XLM", "XRP"],
                  color: Color(red: 0.71, green: 0.73, blue: 0.66), radius: 48, size: 14, angle: 288),
        ],
        btcChange: 0.4,
        watchSignals: [
            .init(level: .ok,
                  trigger: "BTC 跟上、突破 $108,000",
                  consequence: "→ 确认反转，可以追风险"),
            .init(level: .warn,
                  trigger: "山寨涨幅 连续两天萎缩",
                  consequence: "→ 死猫跳，准备撤离高 beta"),
            .init(level: .bear,
                  trigger: "BTC 跌破前低 $103,000",
                  consequence: "→ 假反弹，避险继续"),
        ]
    )

    // MARK: - SOL candle 数据 (24 根 15m)

    static let solCandles: [Candle] = makeSolCandles()

    private static func makeSolCandles() -> [Candle] {
        // 横盘 14 根 + 突破 1 根 + 续涨 9 根
        let ohlc: [(Double, Double, Double, Double, Double)] = [
            // open, high, low, close, volume
            (175.0, 176.5, 174.0, 175.5,  20),
            (175.5, 177.0, 175.0, 176.0,  22),
            (176.0, 176.5, 174.5, 175.0,  20),
            (175.0, 175.5, 173.0, 173.5,  30),
            (173.5, 175.0, 173.0, 174.5,  24),
            (174.5, 176.0, 174.0, 175.5,  22),
            (175.5, 177.0, 175.0, 176.5,  18),
            (176.5, 178.0, 176.0, 177.0,  16),
            (177.0, 177.5, 175.0, 176.0,  22),
            (176.0, 177.0, 174.5, 175.0,  18),
            (175.0, 176.0, 173.5, 174.0,  22),
            (174.0, 175.5, 173.0, 175.0,  20),
            (175.0, 177.5, 175.0, 177.0,  30),
            (177.0, 178.0, 176.0, 177.5,  18),
            // BREAKOUT
            (177.5, 180.5, 177.5, 180.0,  68),
            (180.0, 181.5, 179.5, 181.0,  48),
            (181.0, 183.0, 180.5, 182.5,  55),
            (182.5, 183.0, 181.0, 182.0,  35),
            (182.0, 184.0, 181.5, 183.5,  52),
            (183.5, 184.5, 183.0, 184.0,  42),
            (184.0, 184.8, 183.5, 184.5,  48),
            (184.5, 185.0, 184.0, 184.2,  38),
            (184.2, 184.5, 183.8, 184.0,  52),
            (184.0, 184.5, 183.9, 184.32, 50),
        ]
        let now = Date()
        return ohlc.enumerated().map { (i, c) in
            Candle(open: c.0, high: c.1, low: c.2, close: c.3, volume: c.4,
                   timestamp: now.addingTimeInterval(TimeInterval(-(ohlc.count - i) * 900)))
        }
    }

    // MARK: - 异动卡 (minor)

    static let minorSignals: [Signal] = [
        .init(symbol: .init(ticker: "MEME", pair: "Meme/Sector", name: "Meme 板块",
                            price: 0, change24h: 6.2, volume24hUSD: 0,
                            logo: .init(text: "🐸", gradient: [Color(red: 1.0, green: 0.56, blue: 0.72), Color(red: 0.86, green: 0.35, blue: 0.55)])),
              type: .sector,
              title: "Meme 板块",
              observation: "资金从 L1 流向 Meme · 社交提及 +180%",
              timeAgo: "5 分钟前",
              confidence: 4,
              chartData: .init(points: [0.15, 0.20, 0.30, 0.40, 0.55, 0.70, 0.85, 0.93], color: .wBull)),

        .init(symbol: MockData.arb,
              type: .reversal,
              title: "ARB",
              observation: "$0.745 触发清算瀑布，卖出量 3.2× 平常",
              timeAgo: "8 分钟前",
              confidence: 5,
              chartData: .init(points: [0.85, 0.80, 0.85, 0.70, 0.55, 0.40, 0.25, 0.15], color: .wBear)),

        .init(symbol: .init(ticker: "TAO", pair: "TAO/USDT", name: "Bittensor",
                            price: 472.10, change24h: 2.8, volume24hUSD: 122_000_000,
                            logo: .init(text: "TAO", gradient: [Color(red: 0.29, green: 0.42, blue: 1.0), Color(red: 0.18, green: 0.30, blue: 0.84)])),
              type: .volume,
              title: "TAO",
              observation: "成交量 +680% 价格走平 — 安静吸筹",
              timeAgo: "12 分钟前",
              confidence: 4,
              chartData: .init(points: [0.50, 0.48, 0.55, 0.50, 0.56, 0.52, 0.58, 0.60], color: .wWarn)),

        .init(symbol: .init(ticker: "BTC.D", pair: "BTC.D", name: "BTC 主导率",
                            price: 52.4, change24h: -0.6, volume24hUSD: 0,
                            logo: .init(text: "₿", gradient: [Color(red: 0.97, green: 0.58, blue: 0.10), Color(red: 0.91, green: 0.48, blue: 0)])),
              type: .structure,
              title: "BTC.D 主导率",
              observation: "连续 3h 走弱 · 早期山寨季信号",
              timeAgo: "18 分钟前",
              confidence: 3,
              chartData: .init(points: [0.70, 0.65, 0.62, 0.58, 0.54, 0.50, 0.46, 0.42], color: .wViolet)),
    ]

    // MARK: - 持仓 (Positions)

    static let positions: [Position] = [
        .init(symbol: MockData.sol, side: .long, size: "5.4 SOL",
              entryPrice: 178.20, markPrice: 184.32, leverage: 3,
              margin: 320, liqPrice: 152.40, stopLoss: 176.00,
              pnl: 182.50, pnlPercent: 3.4,
              verdict: .hold,
              verdictReason: "突破 $178.50 有效，量能配合。距阻力位 $192 仍有 4.4% 空间。如跌破 $178 我会平仓。"),

        .init(symbol: MockData.arb, side: .long, size: "2,000 ARB",
              entryPrice: 0.7580, markPrice: 0.7280, leverage: 5,
              margin: 303, liqPrice: 0.620, stopLoss: nil,
              pnl: -148.20, pnlPercent: -3.9,
              verdict: .stopLoss,
              verdictReason: "L2 板块整体破位（OP、MATIC 同跌），无反转信号。继续持有会扩大亏损至强平区间。"),

        .init(symbol: MockData.eth, side: .long, size: "0.5 ETH",
              entryPrice: 4080, markPrice: 4128, leverage: 2,
              margin: 1020, liqPrice: 2080, stopLoss: nil,
              pnl: 24.50, pnlPercent: 1.2,
              verdict: .hold,
              verdictReason: "ETF 增量利好（参见 News），目标 $4,250 仍可期。如 SEC 公告兑现可考虑追加 0.2 ETH。"),
    ]

    // MARK: - 资讯
    static let news: [NewsItem] = [
        .init(category: .etf, source: "SEC.gov", timeAgo: "22 分钟前",
              title: "SEC 批准现货 ETH ETF 增加质押条款",
              aiImpact: "移除了 ETH 生态的重要悬念。ETF 资金流入有望加速，二级受益方包括 L2 和质押相关代币。",
              affectedSymbols: ["ETH", "ARB", "OP", "LDO"]),
        .init(category: .listing, source: "Coinbase", timeAgo: "1 小时前",
              title: "Coinbase 上架 TAO 永续合约",
              aiImpact: "AI 板块流动性增强。历史上 Coinbase 衍生品上币前 48 小时通常伴随 15–25% 涨幅。",
              affectedSymbols: ["TAO", "FET", "RNDR"]),
        .init(category: .macro, source: "BLS", timeAgo: "3 小时前",
              title: "美国 CPI 同比 3.1% · 低于预期 3.3%",
              aiImpact: "偏鸽数据意外。下次会议降息概率从 38% 跃升至 64%。风险资产全线获得买盘。",
              affectedSymbols: ["BTC", "ETH", "SOL", "大盘币"]),
    ]
}
