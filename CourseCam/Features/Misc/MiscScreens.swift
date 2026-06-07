import SwiftUI

// MARK: - Rounds tab

struct RoundsView: View {
    @EnvironmentObject private var store: RoundStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    if store.rounds.isEmpty {
                        ContentUnavailableView("No Rounds Yet",
                                               systemImage: "flag.fill",
                                               description: Text("Tap Start New Round to record your first."))
                            .padding(.top, 80)
                    }
                    ForEach(store.rounds) { RecentRoundCard(round: $0) }
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Rounds")
        }
    }
}

// MARK: - Stats tab

struct StatsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        StatTile(label: "Avg Score", value: "82.3")
                        StatTile(label: "Fairways", value: "54%")
                        StatTile(label: "GIR", value: "39%")
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: "Advanced Analytics")
                        HStack(spacing: 12) {
                            Image(systemName: "crown.fill").foregroundStyle(Theme.accent)
                            Text("Strokes-gained, dispersion, and club distances unlock with CourseCam Pro.")
                                .font(.subheadline).foregroundStyle(Theme.textSecondary)
                            Spacer()
                        }
                        .padding(16)
                        .cardSurface()
                    }
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Stats")
        }
    }
}

// MARK: - Profile tab

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 10) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 72)).foregroundStyle(Theme.accent)
                        Text("Your Profile").font(.title3.bold()).foregroundStyle(Theme.textPrimary)
                        Text("Made for golfers. Built for content.")
                            .font(.subheadline).foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.top, 12)

                    HStack(spacing: 18) {
                        socialIcon("play.rectangle.fill")    // YouTube
                        socialIcon("camera.fill")            // Instagram
                        socialIcon("music.note")             // TikTok
                    }

                    VStack(spacing: 0) {
                        profileRow("Account", "person")
                        Divider().overlay(Theme.stroke)
                        profileRow("CourseCam Pro", "crown.fill")
                        Divider().overlay(Theme.stroke)
                        profileRow("Settings", "gearshape")
                    }
                    .cardSurface()
                }
                .padding()
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Profile")
        }
    }

    private func socialIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.title2).foregroundStyle(Theme.accent)
            .frame(width: 52, height: 52)
            .background(Theme.cardElevated, in: Circle())
    }

    private func profileRow(_ title: String, _ icon: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).foregroundStyle(Theme.accent).frame(width: 24)
            Text(title).foregroundStyle(Theme.textPrimary)
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(Theme.textSecondary)
        }
        .padding(16)
    }
}
