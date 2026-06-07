import Foundation

/// The fusion pipeline, surfaced to the user as a live checklist on the
/// Processing screen. Order matters — each stage depends on the one before.
enum PipelineStage: String, Codable, CaseIterable, Identifiable {
    case syncingGPS
    case detectingShots
    case buildingScorecard
    case addingBRoll
    case editingHighlights

    var id: String { rawValue }

    var title: String {
        switch self {
        case .syncingGPS: return "Syncing GPS Data"
        case .detectingShots: return "Detecting Shots"
        case .buildingScorecard: return "Building Scorecard"
        case .addingBRoll: return "Adding B-Roll"
        case .editingHighlights: return "Editing Highlights"
        }
    }

    var subtitle: String {
        switch self {
        case .syncingGPS: return "Course location and shots"
        case .detectingShots: return "Analyzing swings and impacts"
        case .buildingScorecard: return "Compiling your round"
        case .addingBRoll: return "Placing transitions and cutaways"
        case .editingHighlights: return "Finding best moments"
        }
    }
}

enum StageStatus {
    case pending, active, done
}

/// An auto-cut highlight clip surfaced on the Round Complete screen.
struct Highlight: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var duration: TimeInterval
    var symbol: String = "play.fill"
}
