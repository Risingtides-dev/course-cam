import Foundation

/// Brand constants lifted straight from the marketing one-pager so the app and
/// the storefront tell the same story.
enum Brand {
    static let name = "CourseCam"
    static let tagline = "Press record. Get your vlog."
    static let subtitle = "CourseCam automatically films, tracks, and edits your entire round into a stunning golf vlog."

    // MARK: Pricing (CourseCam Pro)
    static let proPriceMonthly = "$4.99"
    static let proPriceCadence = "/ month"
    static let proTrialDays = 7
    static let proFeatures = [
        "Shot tracer & club detection",
        "Advanced analytics",
        "No watermark",
        "Priority processing",
    ]

    // MARK: How it works
    struct Step: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let symbol: String
    }

    static let howItWorks: [Step] = [
        Step(title: "Press Record",
             detail: "Hit record on the first tee and let CourseCam do the rest.",
             symbol: "camera.fill"),
        Step(title: "We Track",
             detail: "GPS and smart detection track every shot automatically.",
             symbol: "location.fill"),
        Step(title: "AI Edits",
             detail: "Our AI finds the best moments, adds B-roll, overlays, and your scorecard.",
             symbol: "wand.and.stars"),
        Step(title: "Get Your Vlog",
             detail: "Receive a fully edited golf vlog ready to watch, share, and post.",
             symbol: "play.circle.fill"),
    ]
}
