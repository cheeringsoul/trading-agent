//
//  RootView.swift
//  顶层容器：状态栏 (system) + PulseBar + 当前 tab 内容 + 底部 tab + FAB + overlays
//

import SwiftUI

enum MainTab: Hashable { case fav, intel, me }

final class AppState: ObservableObject {
    @Published var currentTab: MainTab = .intel        // 默认进情报
    @Published var showChat: Bool = false              // Agent 聊天
    @Published var showSymbolDetail: Bool = false      // Symbol Detail sheet
    @Published var showChartPage: Bool = false         // K 线页
    @Published var showTradePage: Bool = false         // 交易执行
    @Published var tradeSide: PositionSide = .long
    @Published var selectedSymbol: CryptoSymbol = MockData.sol
}

struct RootView: View {
    @StateObject private var app = AppState()

    var body: some View {
        ZStack(alignment: .bottom) {
            // 主内容：tab content + 顶部 PulseBar
            VStack(spacing: 0) {
                PulseBar()
                Group {
                    switch app.currentTab {
                    case .fav:   FavScreen()
                    case .intel: IntelScreen()
                    case .me:    MeScreen()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .environmentObject(app)

            // 底部 tab bar
            BottomTabBar(currentTab: $app.currentTab)
                .environmentObject(app)

            // 右下角 FAB (Agent)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    AgentFAB()
                        .padding(.trailing, 16)
                        .padding(.bottom, 110)  // 让 tab bar 不挡住
                }
            }
            .environmentObject(app)
            .allowsHitTesting(true)
        }
        .background(Color.wBg.ignoresSafeArea())
        // Overlays
        .fullScreenCover(isPresented: $app.showChat) {
            AgentChat().environmentObject(app)
        }
        .fullScreenCover(isPresented: $app.showChartPage) {
            ChartPage(symbol: app.selectedSymbol).environmentObject(app)
        }
        .fullScreenCover(isPresented: $app.showTradePage) {
            TradePage(symbol: app.selectedSymbol, side: $app.tradeSide).environmentObject(app)
        }
        .sheet(isPresented: $app.showSymbolDetail) {
            SymbolDetailSheet(symbol: app.selectedSymbol).environmentObject(app)
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    RootView()
}
