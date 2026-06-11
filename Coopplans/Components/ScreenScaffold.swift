//
//  ScreenScaffold.swift
//  Coopplans
//
//  Shared screen container: blueprint background + scrolling content with
//  bottom inset so the floating tab bar never covers the last row.
//

import SwiftUI

struct ScreenScaffold<Content: View>: View {
    var bottomInset: CGFloat = 104
    var showGlow: Bool = true
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            BlueprintBackground(showGlow: showGlow)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Space.md) {
                    content()
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, bottomInset)
            }
        }
    }
}

/// Small reusable info row: label on the left, value on the right.
struct InfoRow: View {
    var label: String
    var value: String
    var valueColor: Color = AppColor.textPrimary
    var icon: String? = nil
    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon).foregroundColor(AppColor.accent)
                    .font(.system(size: 13, weight: .semibold)).frame(width: 18)
            }
            Text(label).font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
            Spacer()
            Text(value).font(AppFont.mono(14)).foregroundColor(valueColor)
        }
        .padding(.vertical, 4)
    }
}

/// Toast-style confirmation overlay.
struct ConfirmToast: View {
    var text: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill").foregroundColor(.white)
            Text(text).font(AppFont.semibody(14)).foregroundColor(.white)
        }
        .padding(.horizontal, 18).padding(.vertical, 12)
        .background(Capsule().fill(AppColor.success))
        .shadow(color: AppColor.shadow, radius: 10, y: 4)
    }
}

extension View {
    /// Presents a brief auto-dismissing toast.
    func toast(isShown: Binding<Bool>, text: String) -> some View {
        ZStack {
            self
            if isShown.wrappedValue {
                VStack {
                    Spacer()
                    ConfirmToast(text: text)
                        .padding(.bottom, 120)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isShown.wrappedValue)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                        withAnimation { isShown.wrappedValue = false }
                    }
                }
            }
        }
    }
}
