import SwiftUI
import Combine

/// Drives the capture → processing → complete journey as one full-screen flow.
struct CaptureFlowView: View {
    enum Phase { case selectingCourse, recording, processing, complete }

    @ObservedObject var store: RoundStore
    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase = .selectingCourse
    @State private var courseName: String?
    @State private var savedRound = MockData.pinehurst   // the round just "played"
    @State private var didSave = false

    var body: some View {
        Group {
            switch phase {
            case .selectingCourse:
                CourseSearchView(
                    onSelect: { course in
                        courseName = course.name
                        phase = .recording
                    },
                    onCancel: { dismiss() }
                )
            case .recording:
                RecordView(onFinish: { phase = .processing }, onClose: { dismiss() })
            case .processing:
                ProcessingView(onComplete: {
                    if !didSave {
                        if let courseName { savedRound.courseName = courseName }
                        store.add(savedRound)
                        didSave = true
                    }
                    phase = .complete
                })
            case .complete:
                RoundCompleteView(round: savedRound,
                                  highlights: MockData.highlights,
                                  onClose: { dismiss() })
            }
        }
        .transition(.opacity)
        .animation(.easeInOut, value: phase)
    }
}

// MARK: - Record view model

@MainActor
final class RecordViewModel: ObservableObject {
    @Published var isRecording = true
    @Published var elapsed: TimeInterval = 45 * 60 + 12   // 00:45:12, per storyboard
    @Published var captureMode: CaptureMode = .auto
    @Published var score = 2
    @Published var shotDetected = true

    private var timer: AnyCancellable?

    func start() {
        guard timer == nil else { return }
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, self.isRecording else { return }
                self.elapsed += 1
            }
    }

    /// HH:MM:SS for the recording clock.
    var clock: String {
        let t = Int(elapsed)
        return String(format: "%02d:%02d:%02d", t / 3600, (t % 3600) / 60, t % 60)
    }
}

// MARK: - Record view

struct RecordView: View {
    @StateObject private var model = RecordViewModel()
    var onFinish: () -> Void
    var onClose: () -> Void

    var body: some View {
        ZStack {
            cameraBackdrop
            VStack(spacing: 0) {
                topBar
                Spacer()
                HStack(alignment: .bottom) {
                    leftStatus
                    Spacer()
                    rightStatus
                }
                .padding(.horizontal)
                captureModeControl
                    .padding(.vertical, 12)
                controls
                    .padding(.bottom, 28)
            }
        }
        .background(.black)
        .statusBarHidden()
        .onAppear { model.start() }
    }

    // Simulated viewfinder (no camera in the simulator).
    private var cameraBackdrop: some View {
        LinearGradient(
            colors: [Color(hex: 0x8FB8D8), Color(hex: 0xBFD9C2), Color(hex: 0x3C7A3F), Color(hex: 0x2C5E30)],
            startPoint: .top, endPoint: .bottom
        )
        .overlay(alignment: .center) {
            VStack(spacing: 6) {
                Image(systemName: "figure.golf").font(.system(size: 64)).foregroundStyle(.white.opacity(0.85))
                Text("Live viewfinder").font(.caption).foregroundStyle(.white.opacity(0.6))
            }
        }
        .ignoresSafeArea()
    }

    private var topBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark").font(.headline).foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text("Hole \(MockData.liveHoleNumber)").font(.headline.bold())
                Text("Par \(MockData.liveHolePar)").font(.caption).foregroundStyle(.white.opacity(0.8))
            }
            .foregroundStyle(.white)
            .padding(.leading, 6)

            Spacer()

            HStack(spacing: 6) {
                Circle().fill(Theme.recording).frame(width: 9, height: 9)
                Text(model.clock).font(.subheadline.monospacedDigit().weight(.semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(.black.opacity(0.55), in: Capsule())

            Spacer()

            Text("4K · 60").font(.caption.weight(.semibold)).foregroundStyle(.white)
                .padding(.horizontal, 10).padding(.vertical, 7)
                .background(.black.opacity(0.55), in: Capsule())
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .overlay(alignment: .topTrailing) {
            PillLabel(title: "\(MockData.liveYardsToPin)", subtitle: "Yards to Pin", emphasized: true)
                .offset(y: 60)
                .padding(.trailing)
        }
    }

    private var leftStatus: some View {
        VStack(alignment: .leading, spacing: 8) {
            StatusDot(text: "GPS: Strong")
            StatusDot(text: model.shotDetected ? "Shot Detected" : "Tracking Shots")
        }
        .padding(10)
        .background(.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
    }

    private var rightStatus: some View {
        VStack(alignment: .trailing, spacing: 10) {
            HoleMiniMap(par: MockData.liveHolePar,
                        holeNumber: MockData.liveHoleNumber,
                        dots: MockData.liveHoleShotDots)
            scorePill
        }
    }

    private var scorePill: some View {
        HStack(spacing: 12) {
            Button { if model.score > -10 { model.score -= 1 } } label: {
                Image(systemName: "minus.circle.fill")
            }
            VStack(spacing: 0) {
                Text("Score").font(.caption2).foregroundStyle(.white.opacity(0.7))
                Text(model.score >= 0 ? "+\(model.score)" : "\(model.score)")
                    .font(.title3.bold().monospacedDigit())
            }
            Button { model.score += 1 } label: {
                Image(systemName: "plus.circle.fill")
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 12))
    }

    // Auto is the brand default; Shot / B-Roll are manual overrides.
    private var captureModeControl: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                ForEach(CaptureMode.allCases) { mode in
                    Button { model.captureMode = mode } label: {
                        Text(mode.displayName)
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .foregroundStyle(model.captureMode == mode ? .black : .white)
                            .background(model.captureMode == mode ? Theme.accent : .clear,
                                        in: RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))

            if model.captureMode == .auto {
                Text("Auto-detecting shots — no need to tap")
                    .font(.caption2).foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 40)
    }

    private var controls: some View {
        HStack {
            CircleIconButton(systemImage: "bolt.fill")
            Spacer()
            Button(action: onFinish) {
                ZStack {
                    Circle().stroke(.white, lineWidth: 4).frame(width: 84, height: 84)
                    RoundedRectangle(cornerRadius: 8).fill(Theme.recording).frame(width: 34, height: 34)
                }
            }
            .buttonStyle(.plain)
            .overlay(alignment: .bottom) {
                Text("Tap to Stop").font(.caption).foregroundStyle(.white.opacity(0.85)).offset(y: 24)
            }
            Spacer()
            CircleIconButton(systemImage: "pause.fill")
        }
        .padding(.horizontal, 36)
    }
}

// MARK: - Hole mini-map

struct HoleMiniMap: View {
    var par: Int
    var holeNumber: Int
    var dots: [CGPoint]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Hole \(holeNumber)").font(.caption.bold())
                Spacer()
                Image(systemName: "chevron.right").font(.caption2)
            }
            .foregroundStyle(.white)

            GeometryReader { geo in
                ZStack {
                    Capsule()
                        .fill(Theme.accent.opacity(0.22))
                        .frame(width: geo.size.width * 0.5)
                        .frame(maxWidth: .infinity)
                    Circle()
                        .fill(Theme.accent.opacity(0.55))
                        .frame(width: 20, height: 20)
                        .position(x: geo.size.width / 2, y: 12)
                    Path { p in
                        for (i, d) in dots.enumerated() {
                            let pt = CGPoint(x: d.x * geo.size.width, y: d.y * geo.size.height)
                            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
                        }
                    }
                    .stroke(Theme.accent, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, d in
                        Circle().fill(.white).frame(width: 7, height: 7)
                            .position(x: d.x * geo.size.width, y: d.y * geo.size.height)
                    }
                }
            }
            .frame(width: 84, height: 116)
        }
        .padding(10)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 12))
    }
}
