import SwiftUI

// MARK: - Color Palette

extension Color {
    static let graceAmber      = Color(hex: "#C8813A")
    static let graceGold       = Color(hex: "#E8B86D")
    static let graceCream      = Color(hex: "#FDF6EC")
    static let graceBrown      = Color(hex: "#3D2B1F")
    static let graceRose       = Color(hex: "#D4956A")
    static let graceDeepAmber  = Color(hex: "#A0612A")
    static let graceLightGold  = Color(hex: "#F5D9A8")
    static let graceWarmWhite  = Color(hex: "#FFFBF5")
    static let graceNight      = Color(hex: "#1A0F08")
    static let graceMidnight   = Color(hex: "#2D1F13")
    static let graceSage       = Color(hex: "#8B9E7A")
    static let graceSkyBlue    = Color(hex: "#7A9EBE")
    static let graceRosePetal  = Color(hex: "#E8A0A0")
    static let gracePurple     = Color(hex: "#9B7AB8")

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 200, 129, 58)
        }
        self.init(.sRGB,
                  red:   Double(r) / 255,
                  green: Double(g) / 255,
                  blue:  Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Accent Theme

enum AccentTheme: String, CaseIterable, Codable, Equatable {
    case amber   = "Amber"
    case rose    = "Rose"
    case sage    = "Sage"
    case sky     = "Sky Blue"
    case purple  = "Lavender"

    var primary: Color {
        switch self {
        case .amber:  return .graceAmber
        case .rose:   return .graceRosePetal
        case .sage:   return .graceSage
        case .sky:    return .graceSkyBlue
        case .purple: return .gracePurple
        }
    }

    var secondary: Color {
        switch self {
        case .amber:  return .graceGold
        case .rose:   return Color(hex: "#F5C0C0")
        case .sage:   return Color(hex: "#B5C9A6")
        case .sky:    return Color(hex: "#A8C5DE")
        case .purple: return Color(hex: "#C4A8D8")
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - App Theme Environment

struct AppThemeKey: EnvironmentKey {
    static let defaultValue: AccentTheme = .amber
}

extension EnvironmentValues {
    var appTheme: AccentTheme {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}

// MARK: - Gradients

enum GraceGradient {
    static let warmBackground = LinearGradient(
        colors: [Color(hex: "#FDF6EC"), Color(hex: "#F5E4C8")],
        startPoint: .top, endPoint: .bottom
    )
    static let darkBackground = LinearGradient(
        colors: [Color(hex: "#1A0F08"), Color(hex: "#2D1F13")],
        startPoint: .top, endPoint: .bottom
    )
    static let onboarding = LinearGradient(
        colors: [Color(hex: "#0D0805"), Color(hex: "#1A0F08"), Color(hex: "#3D2B1F")],
        startPoint: .top, endPoint: .bottom
    )
    static let goldenCard = LinearGradient(
        colors: [Color.graceAmber, Color.graceDeepAmber],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let softGlow = RadialGradient(
        colors: [Color.graceGold.opacity(0.4), Color.clear],
        center: .center, startRadius: 0, endRadius: 200
    )
    static func forTheme(_ theme: AccentTheme) -> LinearGradient {
        LinearGradient(
            colors: [theme.primary, theme.secondary],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }
}

// MARK: - Typography

struct GraceFont {
    static func display(_ size: CGFloat = 40) -> Font {
        .system(size: size, weight: .bold, design: .serif)
    }
    static func title(_ size: CGFloat = 28) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }
    static func heading(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    static func bodySerif(_ size: CGFloat = 17) -> Font {
        .system(size: size, weight: .regular, design: .serif)
    }
    static func body(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func label(_ size: CGFloat = 15) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }
    static func caption(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    static func prayerText(_ size: CGFloat = 18) -> Font {
        .system(size: size, weight: .light, design: .serif)
    }
    static func verseText(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .light, design: .serif)
    }
    static func italic(_ size: CGFloat = 17) -> Font {
        Font.system(size: size, weight: .light, design: .serif).italic()
    }
}

// MARK: - Glass Card Modifier

struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var tint: Color = .white
    var tintOpacity: Double = 0.12
    var strokeOpacity: Double = 0.3

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        tint.opacity(tintOpacity),
                                        tint.opacity(tintOpacity * 0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(strokeOpacity),
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.8
                            )
                    )
            )
            .shadow(color: .black.opacity(0.08), radius: 16, x: 0, y: 4)
    }
}

struct WarmCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(colorScheme == .dark ? Color.graceMidnight : Color.graceWarmWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(Color.graceLightGold.opacity(0.4), lineWidth: 0.5)
                    )
                    .shadow(color: Color.graceAmber.opacity(0.12), radius: 12, x: 0, y: 4)
            )
    }
}

// MARK: - Button Styles

struct GracePrimaryButtonStyle: ButtonStyle {
    var theme: AccentTheme = .amber
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(GraceFont.label(16))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(theme.gradient)
                    .shadow(color: theme.primary.opacity(0.45), radius: 14, x: 0, y: 6)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GraceGhostButtonStyle: ButtonStyle {
    var theme: AccentTheme = .amber
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(GraceFont.label(16))
            .foregroundColor(theme.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(theme.primary.opacity(0.5), lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GraceTextButtonStyle: ButtonStyle {
    var color: Color = .graceAmber
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(GraceFont.label(15))
            .foregroundColor(color.opacity(configuration.isPressed ? 0.6 : 1.0))
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - View Extensions

extension View {
    func liquidGlass(cornerRadius: CGFloat = 20, tint: Color = .white, tintOpacity: Double = 0.12) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, tint: tint, tintOpacity: tintOpacity))
    }

    func warmCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(WarmCardModifier(cornerRadius: cornerRadius))
    }

    func gracePrimaryButton(theme: AccentTheme = .amber) -> some View {
        buttonStyle(GracePrimaryButtonStyle(theme: theme))
    }

    func graceGhostButton(theme: AccentTheme = .amber) -> some View {
        buttonStyle(GraceGhostButtonStyle(theme: theme))
    }
}

// MARK: - Haptics

struct GraceHaptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func selection() {
        UISelectionFeedbackGenerator().selectionChanged()
    }
}

// MARK: - Animated Glow Modifier

struct PulsingGlowModifier: ViewModifier {
    @State private var isAnimating = false
    var color: Color = .graceGold

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(isAnimating ? 0.7 : 0.2), radius: isAnimating ? 24 : 8, x: 0, y: 0)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    isAnimating = true
                }
            }
    }
}

extension View {
    func pulsingGlow(color: Color = .graceGold) -> some View {
        modifier(PulsingGlowModifier(color: color))
    }
}
