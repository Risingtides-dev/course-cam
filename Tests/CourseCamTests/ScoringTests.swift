import XCTest
@testable import CourseCam

/// Pure-logic tests for scoring, round generation, and shot metadata.
/// No UI, no IO — these run fast and pin down the math the whole app derives.
final class ScoringTests: XCTestCase {

    func testParTemplateSumsTo72() {
        XCTAssertEqual(MockData.parTemplate.count, 18)
        XCTAssertEqual(MockData.parTemplate.reduce(0, +), 72)
    }

    func testMakeRoundHitsTargetOverPar() {
        let r = MockData.makeRound(course: "Test", courseId: nil, date: Date(), over: 10)
        XCTAssertEqual(r.par, 72)
        XCTAssertEqual(r.strokes, 82)
        XCTAssertEqual(r.relativeToPar, 10)
        XCTAssertEqual(r.holesPlayed, 18)
    }

    func testMakeRoundUnderTargets() {
        XCTAssertEqual(MockData.makeRound(course: "T", courseId: nil, date: Date(), over: 4).strokes, 76)
        XCTAssertEqual(MockData.makeRound(course: "T", courseId: nil, date: Date(), over: 0).strokes, 72)
    }

    func testPinehurstIsPlus10WithBirdieOnSix() {
        let r = MockData.pinehurst
        XCTAssertEqual(r.strokes, 82)
        XCTAssertEqual(r.relativeToPar, 10)
        XCTAssertEqual(r.bestHole?.number, 6)
        XCTAssertEqual(r.bestHole?.scoreName, "Birdie")
        XCTAssertEqual(r.vlogDuration, 18 * 60 + 42)
    }

    func testScoreTextFormatting() {
        let even = MockData.makeRound(course: "T", courseId: nil, date: Date(), over: 0)
        XCTAssertEqual(even.relativeToParText, "E")
        XCTAssertEqual(even.scoreText, "72 (E)")
        XCTAssertEqual(MockData.makeRound(course: "T", courseId: nil, date: Date(), over: 5).relativeToParText, "+5")
    }

    func testHoleScoreNames() {
        func hole(par: Int, strokes: Int) -> Hole {
            Hole(number: 1, par: par, yardage: 400,
                 shots: (0..<strokes).map { Shot(strokeNumber: $0 + 1, type: .putt) })
        }
        XCTAssertEqual(hole(par: 4, strokes: 2).scoreName, "Eagle")
        XCTAssertEqual(hole(par: 4, strokes: 3).scoreName, "Birdie")
        XCTAssertEqual(hole(par: 4, strokes: 4).scoreName, "Par")
        XCTAssertEqual(hole(par: 4, strokes: 5).scoreName, "Bogey")
        XCTAssertEqual(hole(par: 4, strokes: 6).scoreName, "Double Bogey")
    }

    func testShotTypeClipBuffersAndTracerEligibility() {
        XCTAssertTrue(ShotType.drive.tracerEligible)
        XCTAssertTrue(ShotType.approach.tracerEligible)
        XCTAssertFalse(ShotType.putt.tracerEligible)
        XCTAssertFalse(ShotType.chip.tracerEligible)
        XCTAssertEqual(ShotType.drive.clipTrail, 8)
        XCTAssertEqual(ShotType.putt.clipLead, 1.5)
    }

    func testClockTextFormatting() {
        XCTAssertEqual(TimeInterval(62).clockText, "1:02")
        XCTAssertEqual(TimeInterval(18 * 60 + 42).clockText, "18:42")
    }
}
