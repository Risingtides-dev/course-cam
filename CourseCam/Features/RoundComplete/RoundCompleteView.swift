import SwiftUI

struct RoundCompleteView: View {
    let round: Round
    let highlights: [Highlight]
    var onClose: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    hero
                    statsRow
                    highlightsSection
                    actions
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Round Complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onClose) { Image(systemName: "chevron.left") }
                        .foregroundStyle(Theme.textPrimary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Image(systemName: "square.and.arrow.up").foregroundStyle(Theme.textPrimary)
                }
            }
        }
    }

    private var hero: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(hex: 0x8FB8D8), Color(hex: 0x2C5E30)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(round.courseName).font(.title2.bold())
                Text("Round Vlog").font(.subheadline).foregroundStyle(.white.opacity(0.85))
            }
            .foregroundStyle(.white)
            .padding(18)
        }
        .overlay {
            Image(systemName: "play.fill").font(.title).foregroundStyle(.white)
                .frame(width: 58, height: 58).background(.black.opacity(0.3), in: Circle())
        }
        .overlay(alignment: .bottomTrailing) {
            if let d = round.vlogDuration {
                Text(d.clockText).font(.caption.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(.black.opacity(0.55), in: Capsule())
                    .padding(12)
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatTile(label: "Score", value: round.scoreText)
            StatTile(label: "Holes", value: "\(round.holesPlayed)")
            StatTile(label: "Best Hole",
                     value: round.bestHole?.scoreName ?? "—")
        }
    }

    private var highlightsSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Highlights", actionTitle: "View All")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(highlights) { HighlightCard(highlight: $0) }
                }
            }
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            PrimaryButton(title: "Export Video", systemImage: "square.and.arrow.up")
            SecondaryButton(title: "Share", systemImage: "square.and.arrow.up")
            SecondaryButton(title: "Re-edit", systemImage: "pencil")
        }
        .padding(.top, 4)
    }
}

struct StatTile: View {
    let label: String
    let value: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.headline).foregroundStyle(Theme.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(label).font(.caption).foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .cardSurface()
    }
}

struct HighlightCard: View {
    let highlight: Highlight
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                LinearGradient(colors: [Color(hex: 0x4C7A50), Color(hex: 0x223D26)],
                               startPoint: .top, endPoint: .bottom)
                Image(systemName: "play.fill").font(.headline).foregroundStyle(.white)
                    .frame(width: 34, height: 34).background(.black.opacity(0.3), in: Circle())
            }
            .frame(width: 150, height: 96)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(alignment: .bottomTrailing) {
                Text(highlight.duration.clockText)
                    .font(.caption2.weight(.semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 6).padding(.vertical, 3)
                    .background(.black.opacity(0.6), in: Capsule())
                    .padding(6)
            }
            Text(highlight.title).font(.subheadline.weight(.medium)).foregroundStyle(Theme.textPrimary)
        }
    }
}
