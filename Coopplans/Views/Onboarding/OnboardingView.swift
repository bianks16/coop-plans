//
//  OnboardingView.swift
//  Coopplans
//
//  Interactive 4-step onboarding that configures the flock. Each screen has a
//  unique illustrated scene and a distinct interaction:
//   O1 Bird type — tap to burst particles
//   O2 Flock size — drag a dial knob
//   O3 Housing — device-tilt parallax
//   O4 Climate — press-and-hold to build
//  All looping animation stops on disappear.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: AppStore
    @State private var page = 0

    private let ctaTitles = ["Set Type", "Set Flock", "Set Housing", "Build Plan"]

    var body: some View {
        ZStack {
            BlueprintBackground()

            VStack(spacing: 0) {
                // Top bar: Skip
                HStack {
                    Spacer()
                    Button("Skip") {
                        Haptics.tap()
                        finish()
                    }
                    .font(AppFont.semibody(15))
                    .foregroundColor(AppColor.textSecondary)
                    .padding(.horizontal, 16).padding(.vertical, 8)
                }
                .padding(.top, 8)

                TabView(selection: $page) {
                    BirdTypePage().tag(0)
                    FlockSizePage().tag(1)
                    HousingPage().tag(2)
                    ClimatePage(onBuild: finish).tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: page)

                // Bottom controls: dots + CTA
                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { i in
                            Capsule()
                                .fill(i == page ? AppColor.primary : AppColor.border)
                                .frame(width: i == page ? 22 : 8, height: 8)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: page)
                        }
                    }
                    PrimaryButton(title: ctaTitles[page],
                                  icon: page == 3 ? "checkmark.circle.fill" : "arrow.right") {
                        if page < 3 {
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { page += 1 }
                        } else {
                            finish()
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 24)
            }
        }
    }

    private func finish() {
        Haptics.success()
        store.addHistory(.calculated, title: "Plan started",
                         summary: "\(store.flock.planCount) \(store.flock.birdType.title.lowercased()) · \(store.flock.housing.title)")
        store.completeOnboarding()
    }
}

// MARK: - O1 Bird type (tap to burst)

private struct BirdTypePage: View {
    @EnvironmentObject private var store: AppStore
    @State private var burst = 0

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                OnboardHeader(step: "STEP 1", title: "Bird Type",
                              subtitle: "Different birds, different rules. This sets the space, roost and nest-box norms.")

                ZStack {
                    Circle().stroke(AppColor.border, lineWidth: 1).frame(width: 190, height: 190)
                    Circle().stroke(AppColor.primary.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [4,5]))
                        .frame(width: 150, height: 150)
                    ParticleBurst(trigger: burst)
                    Button {
                        burst += 1; Haptics.soft()
                    } label: {
                        ZStack {
                            Circle().fill(AppColor.card).frame(width: 110, height: 110)
                                .shadow(color: AppColor.glow, radius: 14)
                            Image(systemName: store.flock.birdType.icon)
                                .font(.system(size: 50, weight: .semibold))
                                .foregroundColor(AppColor.primary)
                        }
                    }
                    .buttonStyle(PressableStyle())
                }
                .frame(height: 210)

                Text("Tap the bird to celebrate your pick").font(AppFont.caption(12))
                    .foregroundColor(AppColor.textMuted)

                VStack(spacing: 10) {
                    ForEach(BirdType.allCases) { type in
                        OptionCard(title: type.title, subtitle: type.blurb, icon: type.icon,
                                   selected: store.flock.birdType == type) {
                            store.flock.birdType = type
                            burst += 1
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 10)
        }
    }
}

// MARK: - O2 Flock size (drag dial)

private struct FlockSizePage: View {
    @EnvironmentObject private var store: AppStore
    private let maxCount = 50

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                OnboardHeader(step: "STEP 2", title: "Flock Size",
                              subtitle: "How many birds — and how many you plan to add. Drives every target measurement.")

                VStack(spacing: 6) {
                    Text("\(store.flock.currentCount)")
                        .font(.system(size: 64, weight: .heavy, design: .rounded))
                        .foregroundColor(AppColor.primary)
                    Text(store.flock.currentCount == 1 ? "bird" : "birds")
                        .font(AppFont.semibody(15)).foregroundColor(AppColor.textSecondary)
                }

                // Drag dial
                DragDial(value: $store.flock.currentCount, range: 1...maxCount)
                    .frame(height: 64)
                    .padding(.horizontal, 28)
                Text("Drag the knob to set your flock").font(AppFont.caption(12))
                    .foregroundColor(AppColor.textMuted)

                // Bird icon row
                BirdRow(count: store.flock.currentCount, icon: store.flock.birdType.icon)
                    .padding(.horizontal, 20)

                VStack(spacing: 12) {
                    CountField(title: "Planned growth (+ birds)", value: $store.flock.growthCount,
                               range: 0...100, icon: "chart.line.uptrend.xyaxis")
                    HStack {
                        Image(systemName: "target").foregroundColor(AppColor.accent)
                        Text("Building for ")
                            .font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                        + Text("\(store.flock.planCount) birds")
                            .font(AppFont.semibody(14)).foregroundColor(AppColor.textPrimary)
                        Spacer()
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 12).fill(AppColor.accent.opacity(0.10)))
                }
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 10)
        }
    }
}

// MARK: - O3 Housing (tilt parallax)

private struct HousingPage: View {
    @EnvironmentObject private var store: AppStore
    @StateObject private var motion = MotionManager()
    @State private var idle = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                OnboardHeader(step: "STEP 3", title: "Housing",
                              subtitle: "What you'll build. Decides whether we size a run, foraging area and fencing.")

                // Parallax scene
                ZStack {
                    parallaxLayer(depth: 6, color: AppColor.accent.opacity(0.25)) {
                        RoundedRectangle(cornerRadius: 8).stroke(style: StrokeStyle(lineWidth: 1.5, dash: [5,4]))
                            .frame(width: 200, height: 90).offset(y: 40)
                    }
                    parallaxLayer(depth: 14, color: AppColor.primary) {
                        RoundedRectangle(cornerRadius: 8).stroke(lineWidth: 2)
                            .frame(width: 150, height: 80).offset(y: -20)
                    }
                    parallaxLayer(depth: 22, color: AppColor.primary) {
                        Image(systemName: store.flock.housing.icon)
                            .font(.system(size: 40, weight: .semibold))
                            .offset(y: -20)
                    }
                }
                .frame(height: 170)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: Space.radius).fill(AppColor.card).opacity(0.5))
                .overlay(RoundedRectangle(cornerRadius: Space.radius).stroke(AppColor.border, lineWidth: 1))
                .padding(.horizontal, 20)

                Text(motion.isAvailable ? "Tilt your device to explore the plan" : "A blueprint preview of your housing")
                    .font(AppFont.caption(12)).foregroundColor(AppColor.textMuted)

                VStack(spacing: 10) {
                    ForEach(HousingType.allCases) { type in
                        OptionCard(title: type.title, subtitle: type.blurb, icon: type.icon,
                                   selected: store.flock.housing == type) {
                            store.flock.housing = type
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 10)
        }
        .onAppear {
            motion.start()
            if !motion.isAvailable {
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) { idle = true }
            }
        }
        .onDisappear { motion.stop(); idle = false }
    }

    private func parallaxLayer<Content: View>(depth: CGFloat, color: Color,
                                              @ViewBuilder content: () -> Content) -> some View {
        let fallback = idle ? depth : -depth
        let dx = motion.isAvailable ? CGFloat(motion.roll) * depth * 3 : fallback
        let dy = motion.isAvailable ? CGFloat(motion.pitch) * depth * 3 : 0
        return content()
            .foregroundColor(color)
            .offset(x: dx, y: dy)
            .animation(.easeOut(duration: 0.2), value: motion.roll)
    }
}

// MARK: - O4 Climate (press & hold to build)

private struct ClimatePage: View {
    @EnvironmentObject private var store: AppStore
    var onBuild: () -> Void
    @State private var holdProgress: CGFloat = 0
    @State private var pressing = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                OnboardHeader(step: "STEP 4", title: "Climate",
                              subtitle: "Tunes ventilation size, airflow and bedding depth for your weather.")

                VStack(spacing: 10) {
                    ForEach(Climate.allCases) { c in
                        OptionCard(title: c.title, subtitle: c.blurb, icon: c.icon,
                                   selected: store.flock.climate == c) {
                            store.flock.climate = c
                        }
                    }
                }
                .padding(.horizontal, 20)

                // Press & hold ring
                ZStack {
                    Circle().stroke(AppColor.border, lineWidth: 8).frame(width: 120, height: 120)
                    Circle().trim(from: 0, to: holdProgress)
                        .stroke(AppGradient.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .frame(width: 120, height: 120)
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 2) {
                        Image(systemName: "hammer.fill").font(.system(size: 22, weight: .bold))
                            .foregroundColor(AppColor.primary)
                        Text(pressing ? "Building…" : "Hold")
                            .font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
                    }
                }
                .scaleEffect(pressing ? 1.06 : 1)
                .onLongPressGesture(minimumDuration: 1.0, maximumDistance: 50, pressing: { isPressing in
                    pressing = isPressing
                    withAnimation(.easeInOut(duration: isPressing ? 1.0 : 0.25)) {
                        holdProgress = isPressing ? 1 : 0
                    }
                    if isPressing { Haptics.soft() }
                }, perform: {
                    holdProgress = 1
                    onBuild()
                })

                Text("Press and hold to build your plan").font(AppFont.caption(12))
                    .foregroundColor(AppColor.textMuted)
                    .padding(.bottom, 8)
            }
            .padding(.vertical, 10)
        }
    }
}

// MARK: - Shared onboarding pieces

private struct OnboardHeader: View {
    var step: String
    var title: String
    var subtitle: String
    var body: some View {
        VStack(spacing: 8) {
            Text(step).font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundColor(AppColor.accent)
                .padding(.horizontal, 12).padding(.vertical, 5)
                .background(Capsule().fill(AppColor.accent.opacity(0.12)))
            Text(title).font(AppFont.title(28)).foregroundColor(AppColor.textPrimary)
            Text(subtitle).font(AppFont.body(14)).foregroundColor(AppColor.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 28)
        }
        .padding(.top, 6)
    }
}

private struct Particle: Identifiable {
    let id = UUID()
    let dx: CGFloat
    let dy: CGFloat
    let color: Color
}

private struct ParticleBurst: View {
    var trigger: Int
    @State private var fire = false
    private let particles: [Particle] = ParticleBurst.make()

    private static func make() -> [Particle] {
        let colors = [AppColor.primary, AppColor.accent, AppColor.highlight, AppColor.accentHi]
        var result: [Particle] = []
        for i in 0..<14 {
            let angle = Double(i) / 14.0 * 2.0 * Double.pi
            let dist = CGFloat(70 + (i % 3) * 18)
            let dx = CGFloat(cos(angle)) * dist
            let dy = CGFloat(sin(angle)) * dist
            result.append(Particle(dx: dx, dy: dy, color: colors[i % colors.count]))
        }
        return result
    }

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                Circle()
                    .fill(p.color)
                    .frame(width: 9, height: 9)
                    .scaleEffect(fire ? 0.2 : 1)
                    .opacity(fire ? 0 : 1)
                    .offset(x: fire ? p.dx : 0, y: fire ? p.dy : 0)
            }
        }
        .onChange(of: trigger) { _ in
            fire = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
                withAnimation(.easeOut(duration: 0.65)) { fire = true }
            }
        }
    }
}

private struct DragDial: View {
    @Binding var value: Int
    var range: ClosedRange<Int>

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let span = CGFloat(range.upperBound - range.lowerBound)
            let progress = CGFloat(value - range.lowerBound) / max(span, 1)
            let knobX = max(22, min(w - 22, progress * (w - 44) + 22))

            ZStack(alignment: .leading) {
                Capsule().fill(AppColor.secondaryFill).frame(height: 12)
                Capsule().fill(AppGradient.primary).frame(width: knobX, height: 12)
                Circle().fill(AppColor.card)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(AppColor.primary, lineWidth: 3))
                    .shadow(color: AppColor.glow, radius: 8)
                    .overlay(Image(systemName: "arrow.left.and.right")
                        .font(.system(size: 12, weight: .bold)).foregroundColor(AppColor.primary))
                    .position(x: knobX, y: geo.size.height / 2)
            }
            .frame(height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        let ratio = max(0, min(1, (g.location.x - 22) / max(w - 44, 1)))
                        let newVal = Int(round(ratio * span)) + range.lowerBound
                        if newVal != value { value = newVal; Haptics.selection() }
                    }
            )
        }
    }
}

private struct BirdRow: View {
    var count: Int
    var icon: String
    var body: some View {
        let shown = min(count, 12)
        return HStack(spacing: 6) {
            ForEach(0..<shown, id: \.self) { _ in
                Image(systemName: icon).font(.system(size: 16))
                    .foregroundColor(AppColor.primary.opacity(0.85))
            }
            if count > 12 {
                Text("+\(count - 12)").font(AppFont.caption(12)).foregroundColor(AppColor.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 12).fill(AppColor.card))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColor.border, lineWidth: 1))
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: count)
    }
}
