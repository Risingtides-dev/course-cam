import SwiftUI

// MARK: - Palette

enum Theme {
    static let background = Color(hex: 0x0A0C0B)
    static let card = Color(hex: 0x151916)
    static let cardElevated = Color(hex: 0x1E2421)
    static let stroke = Color(hex: 0x2A302C)
    static let accent = Color(hex: 0x3FC04F)       // CourseCam green
    static let accentDim = Color(hex: 0x2E9B3C)
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0x9AA29E)
    static let recording = Color(hex: 0xFF3B30)
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Wordmark

struct Wordmark: View {
    var size: CGFloat = 24
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "camera.viewfinder")
                .font(.system(size: size, weight: .bold))
                .foregroundStyle(Theme.accent)
            HStack(spacing: 0) {
                Text("COURSE").foregroundStyle(Theme.textPrimary)
                Text("CAM").foregroundStyle(Theme.accent)
            }
            .font(.system(size: size, weight: .heavy))
            .tracking(0.5)
        }
    }
}

// MARK: - Reusable pieces

/// Translucent capsule used for on-camera overlays (yards-to-pin, wind, etc).
struct PillLabel: View {
    var title: String
    var subtitle: String?
    var systemImage: String?
    var emphasized: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage { Image(systemName: systemImage).font(.caption2) }
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(emphasized ? .title3.bold() : .subheadline.weight(.semibold))
                if let subtitle {
                    Text(subtitle).font(.caption2).foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .foregroundStyle(Theme.textPrimary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Green/red dot + label (GPS Strong, Shot Detected…).
struct StatusDot: View {
    var text: String
    var color: Color = Theme.accent
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).font(.caption.weight(.medium)).foregroundStyle(Theme.textPrimary)
        }
    }
}

/// Circular camera control (flash, pause, flip).
struct CircleIconButton: View {
    var systemImage: String
    var diameter: CGFloat = 52
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: diameter * 0.36, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: diameter, height: diameter)
                .background(.white.opacity(0.12), in: Circle())
        }
        .buttonStyle(.plain)
    }
}

struct PrimaryButton: View {
    var title: String
    var systemImage: String?
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
                Spacer()
            }
            .padding(.vertical, 16)
            .foregroundStyle(.black)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct SecondaryButton: View {
    var title: String
    var systemImage: String?
    var action: () -> Void = {}
    var body: some View {
        Button(action: action) {
            HStack {
                Spacer()
                if let systemImage { Image(systemName: systemImage) }
                Text(title).fontWeight(.semibold)
                Spacer()
            }
            .padding(.vertical, 16)
            .foregroundStyle(Theme.textPrimary)
            .background(Theme.cardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    var title: String
    var actionTitle: String?
    var action: () -> Void = {}
    var body: some View {
        HStack {
            Text(title).font(.headline).foregroundStyle(Theme.textPrimary)
            Spacer()
            if let actionTitle {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Theme.accent)
            }
        }
    }
}

/// Card background modifier.
extension View {
    func cardSurface(_ color: Color = Theme.card) -> some View {
        self.background(color, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
