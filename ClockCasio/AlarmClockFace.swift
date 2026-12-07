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

/// The counter as a clock dial without hands. Each count above the starting
/// value tints one more hour of the ring clockwise from twelve, and each count
/// below it one more hour anticlockwise. Past twelve counts the ring starts
/// another turn, drawn darker over the full one. The distance from the start
/// is written large in the middle.
struct CounterClockFace: View {
    /// Counts above (positive) or below (negative) the starting value.
    let offset: Int
    let side: CGFloat

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private var radius: CGFloat { side * 0.385 }
    /// Full turns of the ring already completed, and the hours of the
    /// current turn (1 to 12 once the counter has left the start).
    private var laps: Int { max(abs(offset) - 1, 0) / 12 }
    private var hours: Int { abs(offset) - laps * 12 }

    /// An arc of the ring, `hours` long from twelve in the counter's direction.
    private func arc(_ hours: Int, _ color: Color) -> some View {
        // The trim starts at three o'clock, so turn it back to twelve.
        Circle()
            .trim(from: offset > 0 ? 0 : 1 - CGFloat(hours) / 12, to: offset > 0 ? CGFloat(hours) / 12 : 1)
            .stroke(color, style: StrokeStyle(lineWidth: side * 0.15, lineCap: .round))
            .frame(width: radius * 2, height: radius * 2)
            .rotationEffect(.degrees(-90))
    }

    /// How much black is laid over the colour on the first, second and
    /// later turns of the ring.
    private static let darkness: [Double] = [0, 0.5, 0.82]

    /// Whether a darker shade of a later turn lies under this hour number.
    private func isOnDarkArc(_ hour: Int) -> Bool {
        guard laps > 0 else { return false }
        // From the third turn on the whole ring is already dark.
        if laps > 1 { return true }
        return hour == 12 || (offset > 0 ? hour <= hours : hour >= 12 - hours)
    }

    /// Yellow near the start; green from 7 up; red from 5 down.
    private var color: Color {
        if offset >= 7 { return Color(red: 0.05, green: 0.50, blue: 0.15) }
        if offset <= -5 { return Color(red: 0.85, green: 0.15, blue: 0.15) }
        return Color(red: 0.88, green: 0.66, blue: 0.0)
    }

    /// Same thresholds as the ring, dark enough to read on the dial.
    private var numberColor: Color {
        if offset == 0 { return ink }
        if offset >= 7 { return Color(red: 0.04, green: 0.42, blue: 0.12) }
        if offset <= -5 { return Color(red: 0.72, green: 0.10, blue: 0.10) }
        return Color(red: 0.72, green: 0.50, blue: 0.0)
    }

    var body: some View {
        ZStack {
            Circle().stroke(Color.black.opacity(0.08), lineWidth: side * 0.15)
                .frame(width: radius * 2, height: radius * 2)
            if offset != 0 {
                // On a later turn the whole ring keeps the shade of the turn
                // before, and the current turn is drawn over it darker.
                if laps > 0 {
                    arc(12, color.opacity(0.8))
                    arc(12, Color.black.opacity(Self.darkness[min(laps - 1, 2)]))
                }
                arc(hours, color.opacity(0.8))
                arc(hours, Color.black.opacity(Self.darkness[min(laps, 2)]))
            }
            ForEach(1...12, id: \.self) { hour in
                let angle = (Double(hour) * 30 - 90) * .pi / 180
                Text("\(hour)")
                    .font(.system(size: side * 0.095, weight: .heavy))
                    .foregroundColor(isOnDarkArc(hour) ? .white : ink)
                    .offset(x: radius * CGFloat(cos(angle)), y: radius * CGFloat(sin(angle)))
            }
            // How far the counter is from the start, filling the dial, in
            // a darker shade of the colour of the ring.
            Text(offset > 0 ? "+\(offset)" : offset < 0 ? "\u{2212}\(-offset)" : "0")
                .font(.system(size: side * 0.5, weight: .heavy).width(.condensed))
                .foregroundColor(numberColor)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(width: side * 0.52, height: side * 0.5)
        }
    }
}
