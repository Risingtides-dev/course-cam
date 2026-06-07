import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 22) {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").foregroundStyle(Theme.textSecondary)
                    }
                }

                Image(systemName: "crown.fill")
                    .font(.system(size: 44)).foregroundStyle(Theme.accent)

                VStack(spacing: 6) {
                    Text("\(Brand.name) Pro").font(.title.bold()).foregroundStyle(Theme.textPrimary)
                    Text("Elevate your game. Elevate your content.")
                        .font(.subheadline).foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Brand.proFeatures, id: \.self) { feature in
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                            Text(feature).foregroundStyle(Theme.textPrimary)
                            Spacer()
                        }
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity)
                .cardSurface()

                Spacer()

                VStack(spacing: 10) {
                    PrimaryButton(title: "Start \(Brand.proTrialDays)-Day Free Trial") { dismiss() }
                    HStack(spacing: 4) {
                        Text(Brand.proPriceMonthly).fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                        Text(Brand.proPriceCadence).foregroundStyle(Theme.textSecondary)
                        Text("· Cancel anytime").foregroundStyle(Theme.textSecondary)
                    }
                    .font(.footnote)
                }
            }
            .padding()
        }
    }
}

#Preview {
    PaywallView().preferredColorScheme(.dark)
}
