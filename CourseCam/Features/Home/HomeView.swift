import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: RoundStore
    @State private var showCapture = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    startCard
                    recentSection
                    GoProCard()
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Wordmark(size: 19) }
                ToolbarItem(placement: .topBarTrailing) {
                    Image(systemName: "gearshape")
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .fullScreenCover(isPresented: $showCapture) { CaptureFlowView(store: store) }
        }
    }

    private var startCard: some View {
        Button { showCapture = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "camera.fill")
                    .font(.title2)
                    .foregroundStyle(.black)
                    .frame(width: 46, height: 46)
                    .background(.black.opacity(0.15), in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text("Start New Round").font(.headline).foregroundStyle(.black)
                    Text("Record. Track. Create.")
                        .font(.subheadline).foregroundStyle(.black.opacity(0.7))
                }
                Spacer()
            }
            .padding(18)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var recentSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Recent Rounds", actionTitle: "View All")
            ForEach(Array(store.recent.prefix(3))) { round in
                RecentRoundCard(round: round)
            }
        }
    }
}

struct RecentRoundCard: View {
    let round: Round
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.cardElevated)
                Image(systemName: "figure.golf").font(.title2).foregroundStyle(Theme.accent)
            }
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(round.courseName).font(.headline).foregroundStyle(Theme.textPrimary)
                Text(round.dateText).font(.caption).foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(round.scoreText).font(.headline).foregroundStyle(Theme.textPrimary)
                Text("\(round.holesPlayed) Holes").font(.caption).foregroundStyle(Theme.textSecondary)
            }
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(Theme.textSecondary)
        }
        .padding(14)
        .cardSurface()
    }
}

struct GoProCard: View {
    @State private var showPaywall = false
    var body: some View {
        Button { showPaywall = true } label: {
            HStack(spacing: 14) {
                Image(systemName: "crown.fill").foregroundStyle(Theme.accent).font(.title3)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Go Pro").font(.headline).foregroundStyle(Theme.textPrimary)
                    Text("Unlock advanced analytics, shot tracer, and premium editing.")
                        .font(.caption).foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
            }
            .padding(16)
            .cardSurface()
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}

#Preview {
    RootTabView()
        .environmentObject(RoundStore())
        .preferredColorScheme(.dark)
}
