import Foundation

// MARK: - Geometry

/// A plain lat/long pair. Kept free of CoreLocation so models stay Codable and
/// testable; services convert to/from CLLocationCoordinate2D at the edge.
struct GeoPoint: Codable, Hashable {
    var latitude: Double
    var longitude: Double
}

// MARK: - Shots

enum ShotType: String, Codable, CaseIterable, Identifiable {
    case drive, approach, chip, putt, recovery, penalty
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .drive: return "Drive"
        case .approach: return "Approach"
        case .chip: return "Chip / Pitch"
        case .putt: return "Putt"
        case .recovery: return "Recovery"
        case .penalty: return "Penalty"
        }
    }

    /// Seconds of footage to keep before the moment of impact.
    var clipLead: TimeInterval {
        switch self {
        case .drive, .approach, .recovery: return 3
        case .chip: return 2
        case .putt: return 1.5
        case .penalty: return 0
        }
    }

    /// Seconds of footage to keep after impact (ball flight + reaction).
    var clipTrail: TimeInterval {
        switch self {
        case .drive: return 8
        case .approach, .recovery: return 6
        case .chip: return 4
        case .putt: return 3
        case .penalty: return 0
        }
    }

    /// Whether an aerial ball-flight tracer applies to this shot type.
    var tracerEligible: Bool {
        switch self {
        case .drive, .approach, .recovery: return true
        case .chip, .putt, .penalty: return false
        }
    }
}

/// How a clip was tagged at capture time. Auto-detection is the default brand
/// promise ("we detect your shots so you don't have to"); the manual modes are
/// an override / backstop for when detection is unsure.
enum CaptureMode: String, Codable, CaseIterable, Identifiable {
    case auto       // IMU + audio decide
    case shot       // manual override: this is a shot
    case broll      // manual override: this is connective footage
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .auto: return "Auto"
        case .shot: return "Shot"
        case .broll: return "B-Roll"
        }
    }
}

/// Confidence-gated tracer state — "full auto including tracers" must be honest.
enum TracerStatus: String, Codable {
    case traced         // high confidence, rendered into the draft
    case needsReview    // low confidence, one-tap re-seed
    case notApplicable  // chips / putts / penalties

    var label: String {
        switch self {
        case .traced: return "Traced"
        case .needsReview: return "Tap to confirm"
        case .notApplicable: return "—"
        }
    }
}

struct Shot: Identifiable, Codable, Hashable {
    var id = UUID()
    var strokeNumber: Int           // 1-based within the hole
    var type: ShotType
    var distanceYards: Int?         // nil for short game / unknown (GPS too coarse)
    var origin: GeoPoint?
    var club: String?               // inferred; e.g. "Driver", "9-iron"
    var tracer: TracerStatus = .notApplicable
}

// MARK: - Holes & Rounds

struct Hole: Identifiable, Codable, Hashable {
    var id = UUID()
    var number: Int
    var par: Int
    var yardage: Int
    var shots: [Shot] = []

    var strokes: Int { shots.count }
    var relativeToPar: Int { strokes - par }
    var scoreName: String {
        switch relativeToPar {
        case ..<(-2): return "Albatross"
        case -2: return "Eagle"
        case -1: return "Birdie"
        case 0: return "Par"
        case 1: return "Bogey"
        case 2: return "Double Bogey"
        default: return "+\(relativeToPar)"
        }
    }
}

struct Round: Identifiable, Codable, Hashable {
    var id = UUID()
    var courseName: String
    var courseId: String?
    var date: Date
    var holes: [Hole] = []
    var thumbnailSymbol: String = "figure.golf"   // placeholder until real thumbnails
    var vlogDuration: TimeInterval?

    var strokes: Int { holes.reduce(0) { $0 + $1.strokes } }
    var par: Int { holes.reduce(0) { $0 + $1.par } }
    var relativeToPar: Int { strokes - par }
    var holesPlayed: Int { holes.count }

    var relativeToParText: String {
        if relativeToPar == 0 { return "E" }
        return relativeToPar > 0 ? "+\(relativeToPar)" : "\(relativeToPar)"
    }
    /// e.g. "82 (+10)"
    var scoreText: String { "\(strokes) (\(relativeToParText))" }

    /// The single best hole, for the "Best Hole" stat on the summary card.
    var bestHole: Hole? {
        holes.min { $0.relativeToPar < $1.relativeToPar }
    }
}

extension Round {
    var dateText: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }
}

extension TimeInterval {
    /// mm:ss for short clips, fine for round vlog length too.
    var clockText: String {
        let total = Int(self.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
