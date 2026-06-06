import Foundation

// MARK: - Service interfaces
//
// These protocols are the seams between the SwiftUI shell (real today) and the
// native pipeline (real later, on a Mac + device). Each has a mock that lets the
// app run now. The TODOs mark exactly where the heavy lifting lands.

// MARK: Course data

/// Hole geometry + yardages from a course-map vendor.
/// TODO: back with OpenGolfAPI (free/ODbL) for the prototype, then a paid
/// vendor for coverage + hole illustrations (Maps4Golf graphics, Golfbert
/// point-in-polygon for "which hole / on the green").
protocol CourseDataService {
    func course(named name: String) async throws -> Round?
    /// Yards from a point to the pin on a given hole.
    func distanceToPin(from point: GeoPoint, hole: Int) async throws -> Int
}

struct MockCourseDataService: CourseDataService {
    func course(named name: String) async throws -> Round? {
        MockData.recentRounds.first { $0.courseName == name }
    }
    func distanceToPin(from point: GeoPoint, hole: Int) async throws -> Int {
        MockData.liveYardsToPin
    }
}

// MARK: Location (GPS-as-sensor)

/// Wraps Core Location. Mounted-and-still gives the clean averaged fix we pin
/// at the moment of the shot.
/// TODO: real impl over CLLocationManager; average the fix across the clip's
/// stationary window; project the pin from lens → player → green to correct the
/// ~10–15ft camera offset.
protocol LocationService {
    func currentPoint() -> GeoPoint?
}

struct MockLocationService: LocationService {
    func currentPoint() -> GeoPoint? { GeoPoint(latitude: 36.5687, longitude: -121.9501) }
}

// MARK: Shot detection (the cascade)

/// Audio crack → frame refine → shot-type classify. Drives both clip cutting
/// and tracer seeding off the same impact event.
/// TODO: SoundAnalysis (SNClassifySoundRequest) for the crack; Vision + a custom
/// Core ML model for swing confirmation + shot-type + impact-frame. Needs a
/// device and training footage. The IMU (Core Motion) backstop distinguishes
/// mounted (tripod) from handheld so auto-detection knows shot vs B-roll.
protocol ShotDetectionService {
    /// Returns the detected shot type and the confidence the strike was real.
    func classify(audioWindow: Data, motionMounted: Bool) -> (type: ShotType, confidence: Double)?
}

struct MockShotDetectionService: ShotDetectionService {
    func classify(audioWindow: Data, motionMounted: Bool) -> (type: ShotType, confidence: Double)? {
        guard motionMounted else { return nil }    // handheld → B-roll, not a shot
        return (.drive, 0.94)
    }
}

// MARK: Capture (AVFoundation)

/// Owns the AVCaptureSession + recording. Frame-accurate timestamps are the
/// hard requirement here — the tracer is seeded at the impact frame.
/// TODO: AVCaptureSession/AVCaptureMovieFileOutput; expose presentation
/// timestamps so detection can map an impact time → exact frame.
protocol CaptureService {
    var isRecording: Bool { get }
    func startRecording()
    func stopRecording()
}

final class MockCaptureService: CaptureService {
    private(set) var isRecording = false
    func startRecording() { isRecording = true }
    func stopRecording() { isRecording = false }
}

// MARK: Tracer

/// Confidence-gated ball-flight tracer. Static (tripod) camera makes single-cam
/// tracing tractable: background subtraction + a seed at the known impact frame.
/// TODO: Vision tracking / custom detector → parabola fit → Metal/Core Image
/// trail composite. Low confidence returns `.needsReview` for a one-tap re-seed.
protocol TracerService {
    func trace(clipID: UUID, impactFrame: Int) -> TracerStatus
}

struct MockTracerService: TracerService {
    func trace(clipID: UUID, impactFrame: Int) -> TracerStatus { .traced }
}
