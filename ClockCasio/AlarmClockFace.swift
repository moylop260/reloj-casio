import SwiftUI

/// One alarm on the dial of `AlarmClockFace`: the ring is tinted clockwise
/// from `fromHour` to `toHour`.
struct AlarmSpan: Identifiable {
    let fromHour: Int
    let toHour: Int
    let color: Color

    var id: Int { fromHour }
    var length: Int { (toHour - fromHour + 12) % 12 }
}

/// A small clock for a few alarms: each one is a tinted span of the ring with
/// its hours written large in white. The other hours are small and plain,
/// and a single bell sits in the middle.
struct AlarmClockFace: View {
    let spans: [AlarmSpan]
    let side: CGFloat

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private var radius: CGFloat { side * 0.365 }
    private var band: CGFloat { side * 0.21 }

    var body: some View {
        ZStack {
            Circle().stroke(Color.black.opacity(0.08), lineWidth: band)
                .frame(width: radius * 2, height: radius * 2)
            ForEach(spans) { span in
                // Three o'clock is angle zero; each hour is 30 degrees clockwise.
                Circle().trim(from: 0, to: CGFloat(span.length) / 12)
                    .stroke(span.color.opacity(0.9), style: StrokeStyle(lineWidth: band, lineCap: .round))
                    .frame(width: radius * 2, height: radius * 2)
                    .rotationEffect(.degrees(Double(span.fromHour) * 30 - 90))
            }
            ForEach(spans) { span in
                ForEach(0...span.length, id: \.self) { step in
                    let hour = (span.fromHour + step - 1) % 12 + 1
                    let angle = (Double(hour) * 30 - 90) * .pi / 180
                    Text("\(hour)")
                        .font(.system(size: side * 0.18, weight: .heavy).width(.condensed))
                        .foregroundColor(.white)
                        .offset(x: radius * CGFloat(cos(angle)), y: radius * CGFloat(sin(angle)))
                }
            }
            // The hours outside every span, small and plain.
            ForEach(1...12, id: \.self) { hour in
                if !spans.contains(where: { ($0.fromHour...$0.fromHour + $0.length).contains(hour < $0.fromHour ? hour + 12 : hour) }) {
                    let angle = (Double(hour) * 30 - 90) * .pi / 180
                    Text("\(hour)")
                        .font(.system(size: side * 0.1))
                        .foregroundColor(ink)
                        .offset(x: radius * CGFloat(cos(angle)), y: radius * CGFloat(sin(angle)))
                }
            }
            Image(systemName: "bell.fill").font(.system(size: side * 0.2)).foregroundColor(ink)
        }
    }
}
