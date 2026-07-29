import SwiftUI

/// Debug palette screen listing every design token.
public struct DialGalleryView: View {
    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                Text("Dial Palette")
                    .font(DialType.title(24))
                    .foregroundStyle(DialPalette.railwayBlack)

                ForEach(DialPalette.inventory, id: \.name) { item in
                    HStack {
                        RoundedRectangle(cornerRadius: 0)
                            .fill(item.color)
                            .frame(width: 48, height: 48)
                            .overlay(
                                RoundedRectangle(cornerRadius: 0)
                                    .stroke(DialPalette.dialGrey, lineWidth: 0.5)
                            )
                        Text(item.name)
                            .font(DialType.label())
                            .foregroundStyle(DialPalette.railwayBlack)
                    }
                }

                Text("Isotypes")
                    .font(DialType.title())
                    .foregroundStyle(DialPalette.railwayBlack)
                    .padding(.top, 8)

                HStack(spacing: 16) {
                    ForEach(IntakeKind.allCases) { kind in
                        VStack(spacing: 4) {
                            DialIsotype(kind: kind)
                            Text(kind.label)
                                .font(DialType.caption())
                                .foregroundStyle(DialPalette.labelDim)
                        }
                    }
                }

                Text("Typography")
                    .font(DialType.title())
                    .foregroundStyle(DialPalette.railwayBlack)

                Text("Helvetica Neue label")
                    .font(DialType.label())
                Text("12:45")
                    .font(DialType.time(20))
                    .foregroundStyle(DialPalette.railwayBlack)

                DialClockView(
                    dial: DayDial(
                        day: Date(),
                        intakes: [
                            Intake(kind: .breakfast, recordedAt: Date()),
                            Intake(kind: .lunch, recordedAt: Date().addingTimeInterval(14_400))
                        ],
                        signals: [
                            Signal(kind: .bloating, severity: 3, recordedAt: Date().addingTimeInterval(18_000))
                        ],
                        links: []
                    ),
                    showHands: true
                )
                .frame(height: 280)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Palette")
        .navigationBarTitleDisplayMode(.inline)
    }
}
