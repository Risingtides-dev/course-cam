import SwiftUI

@MainActor
final class ProcessingViewModel: ObservableObject {
    @Published var status: [PipelineStage: StageStatus] = [:]
    @Published var progress: Double = 0
    @Published var finished = false

    init() {
        for stage in PipelineStage.allCases { status[stage] = .pending }
    }

    func run() async {
        let stages = PipelineStage.allCases
        for (i, stage) in stages.enumerated() {
            status[stage] = .active
            let start = Double(i) / Double(stages.count)
            let end = Double(i + 1) / Double(stages.count)
            let steps = 18
            for s in 0...steps {
                progress = start + (end - start) * (Double(s) / Double(steps))
                try? await Task.sleep(nanoseconds: 38_000_000)
            }
            status[stage] = .done
        }
        progress = 1
        try? await Task.sleep(nanoseconds: 450_000_000)
        finished = true
    }
}

struct ProcessingView: View {
    @StateObject private var model = ProcessingViewModel()
    var onComplete: () -> Void

    var body: some View {
        VStack(spacing: 26) {
            header
            preview
            stageList
            Spacer()
            progressBar
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background.ignoresSafeArea())
        .task { await model.run() }
        .onChange(of: model.finished) { _, done in if done { onComplete() } }
    }

    private var header: some View {
        Text("Creating Your Vlog")
            .font(.title3.bold())
            .foregroundStyle(Theme.textPrimary)
            .padding(.top, 12)
    }

    private var preview: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x8FB8D8), Color(hex: 0x2C5E30)],
                           startPoint: .top, endPoint: .bottom)
            Image(systemName: "play.fill").font(.title).foregroundStyle(.white)
                .frame(width: 58, height: 58).background(.black.opacity(0.3), in: Circle())
        }
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var stageList: some View {
        VStack(spacing: 18) {
            ForEach(PipelineStage.allCases) { stage in
                StageRow(stage: stage, status: model.status[stage] ?? .pending)
            }
        }
    }

    private var progressBar: some View {
        VStack(spacing: 10) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.cardElevated)
                    Capsule().fill(Theme.accent).frame(width: geo.size.width * model.progress)
                }
            }
            .frame(height: 8)
            Text("Processing… \(Int(model.progress * 100))%")
                .font(.subheadline).foregroundStyle(Theme.textSecondary)
        }
        .padding(.bottom, 8)
    }
}

struct StageRow: View {
    let stage: PipelineStage
    let status: StageStatus

    var body: some View {
        HStack(spacing: 14) {
            statusIcon
                .frame(width: 26, height: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(stage.title).font(.headline).foregroundStyle(Theme.textPrimary)
                Text(stage.subtitle).font(.caption).foregroundStyle(Theme.textSecondary)
            }
            Spacer()
        }
        .opacity(status == .pending ? 0.5 : 1)
    }

    @ViewBuilder private var statusIcon: some View {
        switch status {
        case .done:
            Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Theme.accent)
        case .active:
            ProgressView().tint(Theme.accent)
        case .pending:
            Image(systemName: "circle").font(.title2).foregroundStyle(Theme.textSecondary)
        }
    }
}
