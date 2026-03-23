import SwiftUI

struct MarqueeText: View {
    let text: String
    var font: Font = .body
    var speed: Double = 30.0
    var spacing: CGFloat = 60.0

    @State private var textWidth: CGFloat = 0
    @State private var containerWidth: CGFloat = 0

    private var needsScroll: Bool {
        textWidth > containerWidth && containerWidth > 0
    }

    var body: some View {
        GeometryReader { geo in
            let _ = updateContainerWidth(geo.size.width)

            if needsScroll {
                let totalWidth = textWidth + spacing
                let duration = totalWidth / speed

                TimelineView(.animation) { timeline in
                    let elapsed = timeline.date.timeIntervalSinceReferenceDate
                    let offset = CGFloat(elapsed.truncatingRemainder(dividingBy: duration)) / CGFloat(duration) * totalWidth

                    HStack(spacing: spacing) {
                        Text(text).font(font).fixedSize()
                        Text(text).font(font).fixedSize()
                    }
                    .offset(x: -offset)
                }
                .clipped()
            } else {
                Text(text)
                    .font(font)
                    .lineLimit(1)
            }
        }
        .background(
            Text(text)
                .font(font)
                .fixedSize()
                .hidden()
                .overlay(
                    GeometryReader { proxy in
                        Color.clear.onAppear {
                            textWidth = proxy.size.width
                        }
                        .onChange(of: text) {
                            textWidth = proxy.size.width
                        }
                    }
                )
        )
        .clipped()
    }

    private func updateContainerWidth(_ width: CGFloat) {
        if containerWidth != width {
            DispatchQueue.main.async {
                containerWidth = width
            }
        }
    }
}
