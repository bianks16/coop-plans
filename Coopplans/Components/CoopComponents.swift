//
//  CoopComponents.swift
//  Coopplans
//
//  Reusable, themed building blocks: buttons, fields, headers, tiles, badges.
//

import SwiftUI

// MARK: - Buttons

struct PrimaryButton: View {
    var title: String
    var icon: String? = nil
    var action: () -> Void
    var body: some View {
        Button {
            Haptics.tap(); action()
        } label: {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(AppFont.semibody(16))
            }
            .foregroundColor(AppColor.onPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: Space.radiusSm, style: .continuous)
                    .fill(AppGradient.primary)
            )
            .shadow(color: AppColor.glow, radius: 12, x: 0, y: 6)
        }
        .buttonStyle(PressableStyle())
    }
}

struct SecondaryButton: View {
    var title: String
    var icon: String? = nil
    var action: () -> Void
    var body: some View {
        Button {
            Haptics.tap(); action()
        } label: {
            HStack(spacing: 8) {
                if let icon = icon { Image(systemName: icon) }
                Text(title).font(AppFont.semibody(15))
            }
            .foregroundColor(AppColor.onSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: Space.radiusSm, style: .continuous)
                    .fill(AppColor.secondaryFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Space.radiusSm, style: .continuous)
                    .stroke(AppColor.border, lineWidth: 1)
            )
        }
        .buttonStyle(PressableStyle())
    }
}

/// Compact pill button used for inline actions (Recalc / Compare / Save).
struct ChipButton: View {
    var title: String
    var icon: String
    var kind: Kind = .primary
    var action: () -> Void
    enum Kind { case primary, dim, ghost }

    var body: some View {
        Button {
            Haptics.tap(); action()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 12, weight: .bold))
                Text(title).font(AppFont.caption(13))
            }
            .padding(.horizontal, 13).padding(.vertical, 9)
            .foregroundColor(fg)
            .background(
                Capsule().fill(bg)
            )
            .overlay(Capsule().stroke(border, lineWidth: kind == .ghost ? 1 : 0))
        }
        .buttonStyle(PressableStyle())
    }

    private var fg: Color {
        switch kind {
        case .primary: return AppColor.onPrimary
        case .dim: return Color(.white)
        case .ghost: return AppColor.primary
        }
    }
    private var bg: Color {
        switch kind {
        case .primary: return AppColor.primary
        case .dim: return AppColor.accent
        case .ghost: return Color.clear
        }
    }
    private var border: Color { AppColor.primary.opacity(0.5) }
}

// MARK: - Section header

struct SectionHeader: View {
    var title: String
    var subtitle: String? = nil
    var systemIcon: String? = nil
    var body: some View {
        HStack(spacing: 10) {
            if let systemIcon = systemIcon {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(AppColor.primary.opacity(0.12))
                        .frame(width: 34, height: 34)
                    Image(systemName: systemIcon).foregroundColor(AppColor.primary)
                        .font(.system(size: 15, weight: .bold))
                }
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(AppFont.heading()).foregroundColor(AppColor.textPrimary)
                if let subtitle = subtitle {
                    Text(subtitle).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                }
            }
            Spacer()
        }
    }
}

// MARK: - Requirement / stat tile

struct StatTile: View {
    var icon: String
    var label: String
    var accent: Color = AppColor.primary
    var value: String
    var caption: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(accent)
                Spacer()
            }
            Text(value)
                .font(AppFont.mono(20, weight: .bold))
                .foregroundColor(AppColor.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            Text(label)
                .font(AppFont.caption(11))
                .foregroundColor(AppColor.textSecondary)
                .lineLimit(2)
            if let caption = caption {
                Text(caption).font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(AppColor.textMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm, style: .continuous).fill(AppColor.card))
        .overlay(
            RoundedRectangle(cornerRadius: Space.radiusSm, style: .continuous)
                .stroke(accent.opacity(0.25), lineWidth: 1)
        )
    }
}

// MARK: - Status badge

struct StatusBadge: View {
    var status: ComplianceStatus
    var compact: Bool = false
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: status.icon).font(.system(size: compact ? 10 : 12, weight: .bold))
            if !compact { Text(status.label).font(AppFont.caption(12)) }
        }
        .foregroundColor(.white)
        .padding(.horizontal, compact ? 7 : 10)
        .padding(.vertical, compact ? 5 : 6)
        .background(Capsule().fill(AppColor.status(status)))
    }
}

// MARK: - Numeric input field (edits a metric value shown in user units)

struct MeasureField: View {
    var title: String
    @Binding var metricValue: Double
    var kind: Kind
    var system: UnitSystem
    var icon: String? = nil

    enum Kind { case length, smallLength, area }

    @State private var text: String = ""

    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon).foregroundColor(AppColor.accent)
                    .font(.system(size: 14, weight: .semibold)).frame(width: 20)
            }
            Text(title).font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
            Spacer(minLength: 8)
            TextField("0", text: $text, onEditingChanged: { editing in
                if !editing { commit() }
            })
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .font(AppFont.mono(15))
            .foregroundColor(AppColor.textPrimary)
            .frame(width: 78)
            .onChange(of: text) { _ in commitLive() }
            Text(unitLabel).font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)
                .frame(width: 26, alignment: .leading)
        }
        .padding(.horizontal, 14).padding(.vertical, 11)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.bg))
        .overlay(RoundedRectangle(cornerRadius: Space.radiusSm).stroke(AppColor.border, lineWidth: 1))
        .onAppear { syncText() }
        .onChange(of: system) { _ in syncText() }
    }

    private var unitLabel: String {
        switch kind {
        case .length: return Units.lengthUnit(system)
        case .smallLength: return Units.smallUnit(system)
        case .area: return Units.areaUnit(system)
        }
    }

    private func displayValue() -> Double {
        switch kind {
        case .length: return Units.metresToDisplay(metricValue, system)
        case .smallLength: return Units.cmToDisplay(metricValue, system)
        case .area: return Units.m2ToDisplay(metricValue, system)
        }
    }

    private func toMetric(_ v: Double) -> Double {
        switch kind {
        case .length: return Units.displayToMetres(v, system)
        case .smallLength: return Units.displayToCm(v, system)
        case .area: return system == .metric ? v : v / Units.ft2PerM2
        }
    }

    private func syncText() {
        text = Units.number(displayValue(), kind == .smallLength ? 0 : 2)
    }
    private func commitLive() {
        let cleaned = text.replacingOccurrences(of: ",", with: ".")
        if let v = Double(cleaned), v >= 0 {
            metricValue = toMetric(v)
        }
    }
    private func commit() {
        commitLive()
        syncText()
    }
}

// MARK: - Stepper field (integer count)

struct CountField: View {
    var title: String
    @Binding var value: Int
    var range: ClosedRange<Int> = 0...999
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                Image(systemName: icon).foregroundColor(AppColor.accent)
                    .font(.system(size: 14, weight: .semibold)).frame(width: 20)
            }
            Text(title).font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
            Spacer()
            HStack(spacing: 0) {
                stepBtn("minus") { if value > range.lowerBound { value -= 1; Haptics.selection() } }
                Text("\(value)")
                    .font(AppFont.mono(16, weight: .bold)).foregroundColor(AppColor.textPrimary)
                    .frame(minWidth: 44)
                stepBtn("plus") { if value < range.upperBound { value += 1; Haptics.selection() } }
            }
            .background(RoundedRectangle(cornerRadius: 10).fill(AppColor.bg))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppColor.border, lineWidth: 1))
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.card))
        .overlay(RoundedRectangle(cornerRadius: Space.radiusSm).stroke(AppColor.border, lineWidth: 1))
    }

    private func stepBtn(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(AppColor.primary)
                .frame(width: 38, height: 38)
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: - Selectable option card (onboarding / settings)

struct OptionCard: View {
    var title: String
    var subtitle: String
    var icon: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button {
            Haptics.selection(); action()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(selected ? AppColor.primary : AppColor.primary.opacity(0.10))
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(selected ? .white : AppColor.primary)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(AppFont.semibody(16)).foregroundColor(AppColor.textPrimary)
                    Text(subtitle).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(selected ? AppColor.primary : AppColor.border)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: Space.radius, style: .continuous)
                .fill(selected ? AppColor.cardHover : AppColor.card))
            .overlay(RoundedRectangle(cornerRadius: Space.radius, style: .continuous)
                .stroke(selected ? AppColor.primary : AppColor.border, lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: - Compliance row view

struct ComplianceRowView: View {
    var row: ComplianceRow
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(row.title).font(AppFont.semibody(15)).foregroundColor(AppColor.textPrimary)
                Spacer()
                StatusBadge(status: row.status, compact: true)
            }
            HStack(spacing: 16) {
                labelValue("Norm", row.requiredText, AppColor.primary)
                labelValue("Yours", row.actualText, AppColor.status(row.status))
            }
            Text(row.advice).font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.card))
        .overlay(
            RoundedRectangle(cornerRadius: Space.radiusSm)
                .stroke(AppColor.status(row.status).opacity(0.4), lineWidth: 1)
        )
    }

    private func labelValue(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased()).font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundColor(AppColor.textMuted)
            Text(value).font(AppFont.mono(14)).foregroundColor(color)
        }
    }
}

// MARK: - Disclaimer banner

struct DisclaimerBanner: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "info.circle.fill").foregroundColor(AppColor.accent)
            Text("Approximate guidelines — verify with local regulations before building.")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(AppColor.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Space.radiusSm).fill(AppColor.accent.opacity(0.10)))
    }
}
