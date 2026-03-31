import SwiftUI

// MARK: - Onboarding Container

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @State private var currentPage: Int = 0
    @State private var selectedIntentions: Set<PrayerIntention> = []
    @State private var userName: String = ""

    private let totalPages = 6

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background — given explicit screen dimensions so the
                // internal 520pt circle never inflates the ZStack width.
                OnboardingBackground(page: currentPage, size: geo.size)

                VStack(spacing: 0) {
                    if currentPage > 0 && currentPage < totalPages - 1 {
                        OnboardingProgressDots(current: currentPage, total: totalPages - 1)
                            .padding(.top, 16)
                            .padding(.bottom, 4)
                            .transition(.opacity)
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }

                    currentPageView
                        // Fill all remaining space so .clipped() never cuts off tap targets
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                        .clipped()
                        .id(currentPage)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal:   .move(edge: .leading).combined(with: .opacity)
                        ))
                        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: currentPage)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    let isLastPage = currentPage == totalPages - 1
                    OnboardingNavigationButtons(
                        page: currentPage,
                        canAdvance: canAdvance,
                        onNext: isLastPage ? requestNotificationsAndComplete : advancePage,
                        onSkip: isLastPage ? completeOnboarding : skipToEnd
                    )
                    .padding(.top, 10)
                    .padding(.bottom, 36)
                    .background(
                        LinearGradient(
                            colors: [Color.clear, Color.black.opacity(0.35)],
                            startPoint: .top, endPoint: .bottom
                        )
                        .ignoresSafeArea()
                    )
                }
            }
            // Pin the root ZStack to exact screen bounds
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .onChange(of: currentPage) { GraceHaptics.selection() }
    }

    // MARK: - Page switch

    @ViewBuilder
    private var currentPageView: some View {
        switch currentPage {
        case 0: OnboardingPage1()
        case 1: OnboardingPage2()
        case 2: OnboardingPage3()
        case 3: OnboardingPage4(selectedIntentions: $selectedIntentions)
        case 4: OnboardingPage5(userName: $userName)
        default: OnboardingPage6()
        }
    }

    // MARK: - Actions

    var canAdvance: Bool {
        switch currentPage {
        case 3: return !selectedIntentions.isEmpty
        case 4: return !userName.trimmingCharacters(in: .whitespaces).isEmpty
        default: return true
        }
    }

    func advancePage() {
        if currentPage == 4 {
            appState.userProfile.name = userName.trimmingCharacters(in: .whitespaces)
            appState.userProfile.prayerIntentions = selectedIntentions
        }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            currentPage = min(currentPage + 1, totalPages - 1)
        }
    }

    func skipToEnd() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            currentPage = totalPages - 1
        }
    }

    func requestNotificationsAndComplete() {
        appState.requestNotificationPermission()
        completeOnboarding()
    }

    func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.4)) {
            appState.hasCompletedOnboarding = true
        }
    }
}

// MARK: - Background

struct OnboardingBackground: View {
    let page: Int
    let size: CGSize          // receive actual screen size so we never overflow
    @State private var glowScale: CGFloat = 1.0

    private var bgColors: [Color] {
        switch page {
        case 0:  return [Color(hex: "#0D0805"), Color(hex: "#1A0F08"), Color(hex: "#3D2B1F")]
        case 1:  return [Color(hex: "#0D0805"), Color(hex: "#1F1208"), Color(hex: "#4A2E10")]
        case 2:  return [Color(hex: "#100A05"), Color(hex: "#251505"), Color(hex: "#5C3412")]
        case 3:  return [Color(hex: "#0D0805"), Color(hex: "#1A0F08"), Color(hex: "#3D2B1F")]
        case 4:  return [Color(hex: "#0A0808"), Color(hex: "#1A0F0F"), Color(hex: "#3D2020")]
        case 5:  return [Color(hex: "#080D08"), Color(hex: "#0F1A0F"), Color(hex: "#1F3D1F")]
        default: return [Color(hex: "#0D0805"), Color(hex: "#1A0F08"), Color(hex: "#C8813A").opacity(0.08)]
        }
    }

    // Scale the glow orb relative to screen width so it never overflows
    private var orbDiameter: CGFloat { size.width * 1.15 }

    var body: some View {
        ZStack {
            LinearGradient(colors: bgColors, startPoint: .top, endPoint: .bottom)
            Circle()
                .fill(RadialGradient(
                    colors: [Color.graceGold.opacity(0.15), Color.clear],
                    center: .center, startRadius: 0, endRadius: orbDiameter * 0.5
                ))
                .frame(width: orbDiameter, height: orbDiameter)
                .scaleEffect(glowScale)
                .offset(y: -size.height * 0.15)
                .onAppear {
                    withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                        glowScale = 1.1
                    }
                }
        }
        // Pin to exact screen size, then ignore safe area so the gradient reaches edges
        .frame(width: size.width, height: size.height)
        .clipped()
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.8), value: page)
    }
}

// MARK: - Progress Dots

struct OnboardingProgressDots: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1..<total, id: \.self) { i in
                Capsule()
                    .fill(i == current ? Color.graceGold : Color.white.opacity(0.25))
                    .frame(width: i == current ? 22 : 7, height: 7)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: current)
            }
        }
    }
}

// MARK: - Navigation Buttons

struct OnboardingNavigationButtons: View {
    let page: Int
    let canAdvance: Bool
    let onNext: () -> Void
    let onSkip: () -> Void
    @EnvironmentObject var lm: LanguageManager

    private var buttonLabel: String {
        switch page {
        case 0: return lm.t("onboard.begin")
        case 5: return lm.t("onboard.notify_enable")
        default: return lm.t("onboard.continue")
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            Button(action: { if canAdvance { onNext() } }) {
                HStack(spacing: 8) {
                    Text(buttonLabel)
                        .font(GraceFont.label(17))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            canAdvance
                            ? LinearGradient(colors: [Color.graceAmber, Color.graceDeepAmber],
                                             startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.2)],
                                             startPoint: .leading, endPoint: .trailing)
                        )
                        .shadow(color: canAdvance ? Color.graceAmber.opacity(0.4) : .clear,
                                radius: 12, x: 0, y: 5)
                )
            }
            .disabled(!canAdvance)
            .padding(.horizontal, 28)

            if page == 5 {
                Button(lm.t("onboard.notify_skip"), action: onSkip)
                    .font(GraceFont.caption(14))
                    .foregroundColor(.white.opacity(0.4))
            }
        }
    }
}

// MARK: - Page 1: Welcome

struct OnboardingPage1: View {
    @State private var crossScale: CGFloat = 0.5
    @State private var crossOpacity: Double = 0
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var glowRotation: Double = 0
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 56)

                ZStack {
                    ForEach(0..<3) { i in
                        Circle()
                            .strokeBorder(Color.graceGold.opacity(0.10 - Double(i) * 0.03), lineWidth: 1)
                            .frame(width: CGFloat(120 + i * 40), height: CGFloat(120 + i * 40))
                            .scaleEffect(crossScale)
                    }
                    Circle()
                        .trim(from: 0, to: 0.4)
                        .stroke(
                            LinearGradient(colors: [Color.graceGold.opacity(0.5), Color.clear],
                                           startPoint: .leading, endPoint: .trailing),
                            lineWidth: 2
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(glowRotation))
                    Image(systemName: "cross.fill")
                        .font(.system(size: 52, weight: .thin))
                        .foregroundStyle(LinearGradient(
                            colors: [Color.graceGold, Color.graceAmber],
                            startPoint: .top, endPoint: .bottom))
                        .scaleEffect(crossScale)
                        .opacity(crossOpacity)
                        .shadow(color: Color.graceGold.opacity(0.5), radius: 20)
                }
                .frame(width: 200, height: 200)

                Spacer().frame(height: 36)

                VStack(spacing: 12) {
                    Text("Grace")
                        .font(.system(size: 48, weight: .bold, design: .serif))
                        .foregroundStyle(LinearGradient(
                            colors: [Color.graceGold, Color.graceWarmWhite],
                            startPoint: .top, endPoint: .bottom))
                        .opacity(titleOpacity)
                    Text(lm.t("onboard.page1_sub"))
                        .font(GraceFont.bodySerif(19))
                        .foregroundColor(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .opacity(subtitleOpacity)
                }

                Spacer().frame(height: 28)

                // Stats row — equal columns, no fixed spacing
                HStack(spacing: 0) {
                ForEach([("50K+", lm.t("onboard.stat1")),
                         ("5 min", lm.t("onboard.stat2")),
                         ("89%", lm.t("onboard.stat3"))],
                            id: \.0) { stat in
                        VStack(spacing: 3) {
                            Text(stat.0)
                                .font(.system(size: 17, weight: .bold, design: .rounded))
                                .foregroundColor(Color.graceGold)
                            Text(stat.1)
                                .font(GraceFont.caption(10))
                                .foregroundColor(.white.opacity(0.5))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
                        )
                )
                .padding(.horizontal, 24)
                .opacity(subtitleOpacity)

                Spacer().frame(height: 24)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.7).delay(0.3)) {
                crossScale = 1.0; crossOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.6)) { titleOpacity = 1.0 }
            withAnimation(.easeOut(duration: 0.8).delay(0.9)) { subtitleOpacity = 1.0 }
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                glowRotation = 360
            }
        }
    }
}

// MARK: - Page 2: Five Minutes

struct OnboardingPage2: View {
    @State private var ringProgress: CGFloat = 0
    @State private var contentOpacity: Double = 0
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 48)

                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 11)
                        .frame(width: 140, height: 140)
                    Circle()
                        .trim(from: 0, to: ringProgress)
                        .stroke(
                            LinearGradient(colors: [Color.graceGold, Color.graceAmber],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 11, lineCap: .round)
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 1) {
                        Text("5")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundColor(Color.graceGold)
                        Text("minutes")
                            .font(GraceFont.caption(12))
                            .foregroundColor(.white.opacity(0.55))
                    }
                }

                Spacer().frame(height: 36)

                VStack(spacing: 14) {
                    Text(lm.t("onboard.page2_title"))
                        .font(GraceFont.title(25))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                    Text(lm.t("onboard.page2_sub"))
                        .font(GraceFont.bodySerif(15))
                        .foregroundColor(.white.opacity(0.62))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .padding(.horizontal, 28)

                Spacer().frame(height: 28)

                VStack(spacing: 10) {
                    OnboardingBenefit(icon: "heart.fill",  color: .graceRose,  text: "Reduce anxiety & stress")
                    OnboardingBenefit(icon: "bolt.fill",   color: .graceGold,  text: "Build spiritual strength")
                    OnboardingBenefit(icon: "leaf.fill",   color: .graceSage,  text: "Set a daily intention")
                    OnboardingBenefit(icon: "cross.fill",  color: .graceAmber, text: "Walk closer with God")
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                Spacer().frame(height: 24)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { contentOpacity = 1 }
            withAnimation(.easeInOut(duration: 1.8).delay(0.3)) { ringProgress = 1.0 }
        }
    }
}

struct OnboardingBenefit: View {
    let icon: String
    let color: Color
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(color.opacity(0.15)).frame(width: 36, height: 36)
                Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundColor(color)
            }
            Text(text)
                .font(GraceFont.body(14))
                .foregroundColor(.white.opacity(0.85))
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(color.opacity(0.7))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
                )
        )
    }
}

// MARK: - Page 3: Features Preview

struct OnboardingPage3: View {
    @State private var selectedFeature: Int = 0
    @State private var contentOpacity: Double = 0
    @State private var cycleTimer: Timer?
    @EnvironmentObject var lm: LanguageManager

    var features: [(icon: String, color: Color, title: String, desc: String)] {[
        ("hands.sparkles.fill",       Color.graceGold,    lm.t("onboard.feat1_title"), lm.t("onboard.feat1_desc")),
        ("book.fill",                  Color.graceRose,    lm.t("onboard.feat2_title"), lm.t("onboard.feat2_desc")),
        ("book.closed.fill",           Color.graceSkyBlue, lm.t("onboard.feat3_title"), lm.t("onboard.feat3_desc")),
        ("bell.fill",                  Color.graceSage,    lm.t("onboard.feat4_title"), lm.t("onboard.feat4_desc")),
        ("chart.line.uptrend.xyaxis",  Color.graceAmber,   lm.t("onboard.feat5_title"), lm.t("onboard.feat5_desc")),
        ("sparkles",                   Color.gracePurple,  lm.t("onboard.feat6_title"), lm.t("onboard.feat6_desc")),
    ]}

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 36)

                VStack(spacing: 10) {
                    Text(lm.t("onboard.page3_title"))
                        .font(GraceFont.title(25))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                    Text(lm.t("onboard.page3_sub"))
                        .font(GraceFont.bodySerif(14))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                Spacer().frame(height: 24)

                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                        OnboardingFeatureCard(
                            icon: feature.icon, color: feature.color,
                            title: feature.title, desc: feature.desc,
                            isSelected: selectedFeature == index
                        )
                        .onTapGesture {
                            cycleTimer?.invalidate()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedFeature = index
                            }
                            GraceHaptics.light()
                        }
                    }
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                Spacer().frame(height: 24)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { contentOpacity = 1 }
            cycleTimer = Timer.scheduledTimer(withTimeInterval: 1.8, repeats: true) { _ in
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    selectedFeature = (selectedFeature + 1) % features.count
                }
            }
        }
        .onDisappear { cycleTimer?.invalidate() }
    }
}

struct OnboardingFeatureCard: View {
    let icon: String
    let color: Color
    let title: String
    let desc: String
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(color.opacity(0.18))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(title)
                .font(GraceFont.label(12))
                .foregroundColor(.white)
            Text(desc)
                .font(GraceFont.caption(11))
                .foregroundColor(.white.opacity(0.52))
                .lineSpacing(2)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(isSelected ? color.opacity(0.14) : Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            isSelected ? color.opacity(0.4) : Color.white.opacity(0.07),
                            lineWidth: isSelected ? 1.0 : 0.5
                        )
                )
        )
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - Page 4: Intentions

struct OnboardingPage4: View {
    @Binding var selectedIntentions: Set<PrayerIntention>
    @State private var contentOpacity: Double = 0
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 36)

                VStack(spacing: 10) {
                    Text(lm.t("onboard.intentions_title"))
                        .font(GraceFont.title(27))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                    Text(lm.t("onboard.select_all"))
                        .font(GraceFont.bodySerif(14))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                Spacer().frame(height: 24)

                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(PrayerIntention.allCases, id: \.self) { intention in
                        IntentionButton(
                            intention: intention,
                            isSelected: selectedIntentions.contains(intention)
                        ) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                if selectedIntentions.contains(intention) {
                                    selectedIntentions.remove(intention)
                                } else {
                                    selectedIntentions.insert(intention)
                                }
                            }
                            GraceHaptics.light()
                        }
                    }
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                if !selectedIntentions.isEmpty {
                    Text(lm.t("onboard.great_choices"))
                        .font(GraceFont.caption(13))
                        .foregroundColor(Color.graceGold.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .padding(.top, 16)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .animation(.spring(response: 0.4), value: selectedIntentions.isEmpty)
                }

                Spacer().frame(height: 24)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { contentOpacity = 1 }
        }
    }
}

struct IntentionButton: View {
    let intention: PrayerIntention
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: intention.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(isSelected ? .white : Color.graceGold.opacity(0.8))
                    .frame(width: 16)
                Text(intention.localizedName(lm))
                    .font(GraceFont.body(12))
                    .foregroundColor(isSelected ? .white : .white.opacity(0.75))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(isSelected
                          ? LinearGradient(colors: [Color.graceAmber, Color.graceDeepAmber],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                          : LinearGradient(colors: [Color.white.opacity(0.07), Color.white.opacity(0.04)],
                                           startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .strokeBorder(
                                isSelected ? Color.graceGold.opacity(0.4) : Color.white.opacity(0.1),
                                lineWidth: 0.8
                            )
                    )
            )
            .shadow(color: isSelected ? Color.graceAmber.opacity(0.28) : .clear, radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Page 5: Name

struct OnboardingPage5: View {
    @Binding var userName: String
    @FocusState private var focused: Bool
    @State private var contentOpacity: Double = 0
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 60)

                VStack(spacing: 12) {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(LinearGradient(
                            colors: [Color.graceGold, Color.graceAmber],
                            startPoint: .top, endPoint: .bottom))
                        .shadow(color: Color.graceGold.opacity(0.35), radius: 16)

                    Text(lm.t("onboard.name_title"))
                        .font(GraceFont.title(27))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)

                    Text(lm.t("onboard.name_sub"))
                        .font(GraceFont.bodySerif(14))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .opacity(contentOpacity)

                Spacer().frame(height: 40)

                ZStack(alignment: .leading) {
                    if userName.isEmpty {
                        Text(lm.t("onboard.name_placeholder"))
                            .font(GraceFont.bodySerif(16))
                            .foregroundColor(.white.opacity(0.28))
                            .padding(.horizontal, 20)
                    }
                    TextField("", text: $userName)
                        .font(GraceFont.bodySerif(16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .focused($focused)
                        .submitLabel(.done)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)
                }
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(
                                    focused ? Color.graceGold.opacity(0.55) : Color.white.opacity(0.14),
                                    lineWidth: 1
                                )
                        )
                )
                .padding(.horizontal, 28)
                .opacity(contentOpacity)

                if !userName.isEmpty {
                    Text("\(lm.t("onboard.welcome_name")), \(userName) 🙏")
                        .font(GraceFont.bodySerif(15))
                        .foregroundColor(Color.graceGold.opacity(0.85))
                        .padding(.top, 14)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                        .animation(.spring(response: 0.4), value: userName.isEmpty)
                }

                Spacer().frame(height: 24)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { contentOpacity = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { focused = true }
        }
    }
}

// MARK: - Page 6: Notifications

struct OnboardingPage6: View {
    @State private var contentOpacity: Double = 0
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                Spacer().frame(height: 56)

                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(Color.graceGold.opacity(0.1)).frame(width: 108, height: 108)
                        Circle().fill(Color.graceGold.opacity(0.05)).frame(width: 148, height: 148)
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 46))
                            .foregroundStyle(LinearGradient(
                                colors: [Color.graceGold, Color.graceAmber],
                                startPoint: .top, endPoint: .bottom))
                            .shadow(color: Color.graceGold.opacity(0.4), radius: 16)
                    }
                    .pulsingGlow(color: .graceGold)

                    VStack(spacing: 10) {
                        Text(lm.t("onboard.notify_title"))
                            .font(GraceFont.title(27))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                        Text(lm.t("onboard.notify_sub"))
                            .font(GraceFont.bodySerif(14))
                            .foregroundColor(.white.opacity(0.62))
                            .multilineTextAlignment(.center)
                            .lineSpacing(4)
                            .padding(.horizontal, 12)
                    }
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                Spacer().frame(height: 32)

                HStack(alignment: .top, spacing: 10) {
                    notificationPreview(time: "8:00 AM",
                                        message: lm.t("onboard.notify_preview1"))
                    notificationPreview(time: "9:00 PM",
                                        message: lm.t("onboard.notify_preview2"))
                }
                .padding(.horizontal, 24)
                .opacity(contentOpacity)

                Spacer().frame(height: 24)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { contentOpacity = 1 }
        }
    }

    @ViewBuilder
    func notificationPreview(time: String, message: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                Image(systemName: "cross.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.graceGold)
                Text("Grace · \(time)")
                    .font(GraceFont.caption(10))
                    .foregroundColor(.white.opacity(0.38))
                Spacer()
            }
            Text(message)
                .font(GraceFont.caption(11))
                .foregroundColor(.white.opacity(0.78))
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.white.opacity(0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
                )
        )
    }
}
