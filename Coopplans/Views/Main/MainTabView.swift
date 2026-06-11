//
//  MainTabView.swift
//  Coopplans
//
//  The main app shell: a custom blueprint tab bar over four sections, each in
//  its own NavigationView so tool screens push cleanly.
//

import SwiftUI

struct MainTabView: View {
    @State private var tab: Tab = .plan

    enum Tab: Int, CaseIterable {
        case plan, reports, history, settings
        var title: String {
            switch self {
            case .plan: return "Plan"
            case .reports: return "Reports"
            case .history: return "History"
            case .settings: return "Settings"
            }
        }
        var icon: String {
            switch self {
            case .plan: return "ruler.fill"
            case .reports: return "doc.text.fill"
            case .history: return "clock.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            AppColor.bg.ignoresSafeArea()

            Group {
                switch tab {
                case .plan:     navWrap { DashboardView() }
                case .reports:  navWrap { ReportsView() }
                case .history:  navWrap { HistoryView() }
                case .settings: navWrap { SettingsView() }
                }
            }

            CustomTabBar(selected: $tab)
        }
    }

    private func navWrap<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        NavigationView { content() }
            .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct CustomTabBar: View {
    @Binding var selected: MainTabView.Tab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTabView.Tab.allCases, id: \.rawValue) { t in
                Button {
                    Haptics.selection()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { selected = t }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if selected == t {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(AppColor.primary.opacity(0.14))
                                    .frame(width: 46, height: 32)
                            }
                            Image(systemName: t.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(selected == t ? AppColor.primary : AppColor.textMuted)
                        }
                        .frame(height: 32)
                        Text(t.title)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundColor(selected == t ? AppColor.primary : AppColor.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PressableStyle())
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 6)
        .background(
            AppColor.card
                .overlay(Rectangle().fill(AppColor.border).frame(height: 1), alignment: .top)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
