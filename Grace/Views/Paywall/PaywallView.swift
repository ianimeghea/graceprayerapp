import SwiftUI
import StoreKit
import FacebookCore

struct PaywallView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    // StoreKit State
    @State private var products: [Product] = []
    @State private var purchasedProductIDs = Set<String>()
    @State private var isLoading = false
    @State private var errorMessage: String?

    // UI State
    @State private var selectedPlan: Int = 1
    @State private var appeared: Bool = false
    @State private var isPurchasing = false

    var features: [(icon: String, color: Color, text: String)] {[
        ("hands.sparkles.fill",       Color.graceGold,     lm.t("paywall.feat1")),
        ("music.note",                 Color.graceSkyBlue,  lm.t("paywall.feat2")),
        ("flame.fill",                 Color.graceAmber,    lm.t("paywall.feat3")),
        ("square.and.pencil",          Color.graceRose,     lm.t("paywall.feat4")),
        ("bubble.left.and.bubble.right.fill", Color.graceSage, lm.t("paywall.feat5")),
        ("bell.fill",                  Color.gracePurple,   lm.t("paywall.feat6")),
        ("paintbrush.fill",            Color.graceGold,     lm.t("paywall.feat7")),
        ("book.fill",                  Color.graceRose,     lm.t("paywall.feat8")),
    ]}
    
    var productIDs: [String] {
        [
            "com.grace.premium.weekly",
            "com.grace.premium.annual",
            "com.grace.premium.lifetime"
        ]
    }
    
    var selectedProduct: Product? {
        guard selectedPlan < products.count else { return nil }
        return products[selectedPlan]
    }
    
    var isPremium: Bool {
        !purchasedProductIDs.isEmpty
    }

    var body: some View {
        ZStack {
            // Warm background
            (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                .ignoresSafeArea()
            
            // Warm gradient overlay
            LinearGradient(
                colors: [
                    Color.graceAmber.opacity(0.08),
                    Color.graceGold.opacity(0.05),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Close button
                    HStack {
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.5))
                                .padding(10)
                                .background(Circle().fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.graceBrown.opacity(0.06)))
                        }
                    }
                    .padding(.top, 16)
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 20)

                    // Header
                    VStack(spacing: 14) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(LinearGradient(
                                colors: [Color.graceGold, Color.graceAmber],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .shadow(color: Color.graceGold.opacity(0.3), radius: 12)
                            .offset(y: appeared ? 0 : -10)
                            .opacity(appeared ? 1 : 0)

                        Text(lm.t("premium.grace_premium"))
                            .font(GraceFont.title(32))
                            .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                            .offset(y: appeared ? 0 : -10)
                            .opacity(appeared ? 1 : 0)

                        Text(lm.t("paywall.subtitle"))
                            .font(GraceFont.bodySerif(17))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.65) : Color.graceBrown.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .padding(.horizontal, 24)
                            .offset(y: appeared ? 0 : -10)
                            .opacity(appeared ? 1 : 0)
                    }

                    Spacer().frame(height: 32)

                    // Feature list
                    VStack(spacing: 12) {
                        ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(feature.color.opacity(0.12))
                                        .frame(width: 44, height: 44)
                                    Image(systemName: feature.icon)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(feature.color)
                                }
                                Text(feature.text)
                                    .font(GraceFont.body(16))
                                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.88) : Color.graceBrown)
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(feature.color)
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(colorScheme == .dark ? Color.white.opacity(0.04) : .white)
                                    .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.2 : 0.06), radius: 8, x: 0, y: 2)
                            )
                            .offset(y: appeared ? 0 : 20)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.05), value: appeared)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 32)

                    // Plan selector
                    if isLoading {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(Color.graceGold)
                            .frame(height: 200)
                    } else if products.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 32))
                                .foregroundColor(Color.graceAmber.opacity(0.6))
                            Text(lm.t("paywall.load_error"))
                                .font(GraceFont.body(15))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : Color.graceBrown.opacity(0.6))
                            Button(lm.t("paywall.try_again")) {
                                Task {
                                    await loadProducts()
                                }
                            }
                            .font(GraceFont.label(14))
                            .foregroundColor(Color.graceGold)
                        }
                        .frame(height: 200)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(Array(products.enumerated()), id: \.offset) { index, product in
                                PaywallProductCard(
                                    product: product,
                                    badge: index == 1 ? lm.t("paywall.best_value") : "",
                                    isSelected: selectedPlan == index
                                ) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedPlan = index
                                    }
                                    GraceHaptics.light()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .offset(y: appeared ? 0 : 20)
                        .opacity(appeared ? 1 : 0)
                    }

                    Spacer().frame(height: 28)

                    // Error message
                    if let error = errorMessage {
                        Text(error)
                            .font(GraceFont.caption(13))
                            .foregroundColor(.red.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 8)
                    }

                    // Primary CTA
                    Button {
                        Task {
                            await handlePurchase()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            if isPurchasing {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 16, weight: .semibold))
                                Text(selectedProduct?.subscription?.introductoryOffer != nil ? lm.t("paywall.start_trial") : lm.t("paywall.subscribe"))
                                    .font(GraceFont.label(18))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(LinearGradient(colors: [Color.graceAmber, Color.graceDeepAmber],
                                                     startPoint: .leading, endPoint: .trailing))
                                .shadow(color: Color.graceAmber.opacity(0.35), radius: 12, x: 0, y: 4)
                        )
                    }
                    .disabled(isPurchasing || products.isEmpty)
                    .opacity((isPurchasing || products.isEmpty) ? 0.6 : 1.0)
                    .padding(.horizontal, 20)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)

                    // Secondary — visible "not now"
                    Button { dismiss() } label: {
                        Text(lm.t("paywall.maybe_later"))
                            .font(GraceFont.label(16))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : Color.graceBrown.opacity(0.6))
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(colorScheme == .dark ? Color.white.opacity(0.15) : Color.graceBrown.opacity(0.2), lineWidth: 1.5)
                            )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .offset(y: appeared ? 0 : 20)
                    .opacity(appeared ? 1 : 0)

                    VStack(spacing: 6) {
                        if let product = selectedProduct {
                            Text(String(format: lm.t("paywall.after_trial"), product.displayPrice))
                                .font(GraceFont.caption(12))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.35) : Color.graceBrown.opacity(0.45))
                                .multilineTextAlignment(.center)
                        }
                        
                        HStack(spacing: 8) {
                            Button {
                                Task {
                                    await restorePurchases()
                                    if isPremium {
                                        appState.isPremium = true
                                        GraceHaptics.success()
                                        dismiss()
                                    }
                                }
                            } label: {
                                if isLoading {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .tint(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                                } else {
                                    Text(lm.t("paywall.restore"))
                                }
                            }
                            .font(GraceFont.caption(13))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                            .disabled(isLoading)
                            
                            Text("•")
                                .font(GraceFont.caption(13))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : Color.graceBrown.opacity(0.35))
                            
                            Link(lm.t("paywall.terms"), destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                                .font(GraceFont.caption(13))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))

                            Text("•")
                                .font(GraceFont.caption(13))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : Color.graceBrown.opacity(0.35))

                            Link(lm.t("paywall.privacy"), destination: URL(string: "https://app.netlify.com/projects/grace-prayers-privacy/overview")!)
                                .font(GraceFont.caption(13))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.15)) {
                appeared = true
            }
        }
        .task {
            await loadProducts()
            await updatePurchasedProducts()
            
            // Always sync AppState with actual transaction status
            let hasActiveSubscription = isPremium
            appState.isPremium = hasActiveSubscription
            
        }
    }
    
    // MARK: - StoreKit Functions
    
    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let loadedProducts = try await Product.products(for: productIDs)
            
            // Sort products: weekly, annual, lifetime
            products = loadedProducts.sorted { product1, product2 in
                let order = [
                    "com.grace.premium.weekly": 0,
                    "com.grace.premium.annual": 1,
                    "com.grace.premium.lifetime": 2
                ]
                return order[product1.id] ?? 0 < order[product2.id] ?? 0
            }
            
            isLoading = false
        } catch {
            errorMessage = lm.t("paywall.load_error_retry")
            isLoading = false
        }
    }
    
    func updatePurchasedProducts() async {
        var purchasedIDs = Set<String>()
        
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else {
                continue
            }
            
            if transaction.revocationDate == nil {
                purchasedIDs.insert(transaction.productID)
            }
        }
        
        purchasedProductIDs = purchasedIDs
    }
    
    func restorePurchases() async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
            isLoading = false
        } catch {
            errorMessage = lm.t("paywall.restore_error")
            isLoading = false
        }
    }
    
    // MARK: - Purchase Handler
    
    func handlePurchase() async {
        guard let product = selectedProduct else { return }
        
        isPurchasing = true
        errorMessage = nil
        
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedProducts()
                await transaction.finish()

                // Track purchase in Facebook for ad attribution
                let amount = NSDecimalNumber(decimal: product.price).doubleValue
                let currency = product.priceFormatStyle.locale.currency?.identifier ?? "USD"
                AppEvents.shared.logPurchase(amount: amount, currency: currency)

                // Purchase successful
                appState.isPremium = true
                GraceHaptics.success()
                
                // Small delay for haptic feedback
                try? await Task.sleep(nanoseconds: 500_000_000)
                isPurchasing = false
                dismiss()
                
            case .userCancelled:
                isPurchasing = false
                
            case .pending:
                isPurchasing = false
                errorMessage = lm.t("paywall.purchase_pending")
                
            @unknown default:
                isPurchasing = false
            }
        } catch {
            isPurchasing = false
            errorMessage = lm.t("paywall.purchase_failed")
        }
    }
    
    func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum StoreError: Error {
    case failedVerification
}

// MARK: - Product Card

struct PaywallProductCard: View {
    let product: Product
    let badge: String
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    private var displayName: String {
        if product.id.contains("weekly") {
            return lm.t("paywall.plan_monthly")
        } else if product.id.contains("annual") {
            return lm.t("paywall.plan_annual")
        } else {
            return lm.t("paywall.plan_lifetime")
        }
    }

    private var displayPeriod: String {
        if product.id.contains("weekly") {
            return lm.t("paywall.per_month")
        } else if product.id.contains("annual") {
            return lm.t("paywall.per_year")
        } else {
            return lm.t("paywall.once")
        }
    }

    private var perDayText: String {
        if product.id.contains("weekly") {
            return "$0.17/day"
        } else if product.id.contains("annual") {
            return "$0.08/day"
        } else {
            return lm.t("paywall.forever")
        }
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Radio button
                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? Color.graceGold : (colorScheme == .dark ? Color.white.opacity(0.25) : Color.graceBrown.opacity(0.25)), lineWidth: 2)
                        .frame(width: 24, height: 24)
                    if isSelected {
                        Circle()
                            .fill(Color.graceGold)
                            .frame(width: 12, height: 12)
                    }
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(displayName)
                            .font(GraceFont.label(16))
                            .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                        if !badge.isEmpty {
                            Text(badge)
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Color.graceGold))
                        }
                    }
                    Text(perDayText)
                        .font(GraceFont.caption(12))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.55))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(product.displayPrice)
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundColor(isSelected ? Color.graceGold : (colorScheme == .dark ? .white : Color.graceBrown))
                    Text(displayPeriod)
                        .font(GraceFont.caption(11))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.5))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isSelected 
                          ? (colorScheme == .dark ? Color.graceAmber.opacity(0.12) : Color.graceGold.opacity(0.08))
                          : (colorScheme == .dark ? Color.white.opacity(0.04) : .white))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(
                                isSelected ? Color.graceGold.opacity(0.5) : (colorScheme == .dark ? Color.white.opacity(0.1) : Color.graceBrown.opacity(0.15)),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
                    .shadow(color: isSelected ? Color.graceGold.opacity(0.2) : Color.black.opacity(colorScheme == .dark ? 0 : 0.04), radius: isSelected ? 8 : 4, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
