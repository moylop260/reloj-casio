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

/// A home-screen clock icon in the usual style: a white dial on black that
/// shows the time of day. Its thin red seconds hand does not run: it shows
/// `offset`, two and a half seconds for each unit, so it rests on 12 at
/// zero, sits on the 1 at +2 and on the 11 at -2, and is back on 12 after
/// twenty-four units.
/// The hand is green above zero, red below it and orange at zero.
struct ClockIcon: View {
    let date: Date
    let offset: Int
    let side: CGFloat

    private var handColor: Color {
        if offset > 0 { return Color(red: 0.10, green: 0.66, blue: 0.22) }
        if offset < 0 { return Color(red: 0.90, green: 0.12, blue: 0.12) }
        return Color(red: 1.0, green: 0.58, blue: 0.0)
    }

    private func hand(_ turns: Double, length: CGFloat, width: CGFloat, color: Color) -> some View {
        Capsule().fill(color)
            .frame(width: side * width, height: side * length)
            .offset(y: -side * length / 2)
            .rotationEffect(.degrees(turns * 360))
    }

    var body: some View {
        let parts = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
        let minutes = Double(parts.minute ?? 0) + Double(parts.second ?? 0) / 60
        let seconds = Double((offset % 24 + 24) % 24) * 2.5
        let hours = Double((parts.hour ?? 0) % 12) + minutes / 60
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.235, style: .continuous).fill(Color.black)
            Circle().fill(Color.white).frame(width: side * 0.84, height: side * 0.84)
            ForEach(1...12, id: \.self) { hour in
                let angle = (Double(hour) * 30 - 90) * .pi / 180
                Text("\(hour)")
                    .font(.system(size: side * 0.105, weight: .semibold))
                    .foregroundColor(.black)
                    .offset(x: side * 0.33 * CGFloat(cos(angle)), y: side * 0.33 * CGFloat(sin(angle)))
            }
            hand(hours / 12, length: 0.2, width: 0.04, color: .black)
            hand(minutes / 60, length: 0.31, width: 0.03, color: .black)
            hand(seconds / 60, length: 0.34, width: 0.02, color: handColor)
            Circle().fill(handColor).frame(width: side * 0.055, height: side * 0.055)
        }
        .frame(width: side, height: side)
    }
}
