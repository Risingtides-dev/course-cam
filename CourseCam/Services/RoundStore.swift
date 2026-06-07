import Foundation
import Combine

/// The app's round library, persisted as JSON in the documents directory.
/// This is the v0 persistence layer — deliberately Codable-over-files (not
/// SwiftData) so it matches the existing model structs exactly and carries no
/// migration risk. Swap to SwiftData/CloudKit later behind this same interface.
@MainActor
final class RoundStore: ObservableObject {
    @Published private(set) var rounds: [Round] = []

    private let fileURL: URL

    init(filename: String = "rounds.json") {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = dir.appendingPathComponent(filename)
        load()
    }

    /// Most recent first (already maintained on insert).
    var recent: [Round] { rounds }

    func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Round].self, from: data) else {
            // First launch (or unreadable file): seed the sample library.
            rounds = MockData.seedLibrary
            save()
            return
        }
        rounds = decoded
    }

    func add(_ round: Round) {
        rounds.insert(round, at: 0)
        save()
    }

    func delete(_ round: Round) {
        rounds.removeAll { $0.id == round.id }
        save()
    }

    func delete(at offsets: IndexSet) {
        rounds.remove(atOffsets: offsets)
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(rounds) else { return }
        // Atomic write so a crash mid-save can't corrupt the library.
        try? data.write(to: fileURL, options: [.atomic])
    }
}
