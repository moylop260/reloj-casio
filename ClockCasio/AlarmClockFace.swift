import SwiftUI

/// A small clock for one alarm: the hour numbers in a ring, the span between
/// two hours tinted, and a bell in the middle.
struct AlarmClockFace: View {
    /// The ring is tinted clockwise from this hour to `toHour`.
    let fromHour: Int
    let toHour: Int
    let color: Color
    let textColor: Color
    var upsideDownBell = false
    let side: CGFloat

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private var radius: CGFloat { side * 0.385 }
    private var span: Int { (toHour - fromHour + 12) % 12 }

    var body: some View {
        ZStack {
            Circle().stroke(Color.black.opacity(0.08), lineWidth: side * 0.15)
                .frame(width: radius * 2, height: radius * 2)
            // Three o'clock is angle zero; each hour is 30 degrees clockwise.
            Circle().trim(from: 0, to: CGFloat(span) / 12)
                .stroke(color.opacity(0.9), style: StrokeStyle(lineWidth: side * 0.15, lineCap: .round))
                .frame(width: radius * 2, height: radius * 2)
                .rotationEffect(.degrees(Double(fromHour) * 30 - 90))
            ForEach(1...12, id: \.self) { hour in
                let angle = (Double(hour) * 30 - 90) * .pi / 180
                // The hours on the tinted span stand out: white and larger.
                let tinted = (hour - fromHour + 12) % 12 <= span
                Text("\(hour)")
                    .font(.system(size: side * (tinted ? 0.125 : 0.095), weight: .heavy))
                    .foregroundColor(tinted ? .white : ink)
                    .offset(x: radius * CGFloat(cos(angle)), y: radius * CGFloat(sin(angle)))
            }
            Image(systemName: "bell.fill").font(.system(size: side * 0.22)).foregroundColor(textColor)
                .scaleEffect(y: upsideDownBell ? -1 : 1)
        }
    }
}

/// The counter as a clock that reads twelve o'clock at the start. Each count above
/// the starting value tints one more hour of the ring clockwise from twelve,
/// and each count below it one more hour anticlockwise. Past twelve counts the
/// ring starts another turn, drawn darker over the full one.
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

    private var handColor: Color {
        if offset > 0 { return Color(red: 0.04, green: 0.42, blue: 0.12) }
        if offset < 0 { return Color(red: 0.72, green: 0.10, blue: 0.10) }
        return ink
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
            // The hands tell the direction: 12:00 at the start, 12:15 in
            // green above it and 12:45 in red below it.
            Capsule().fill(handColor).frame(width: side * 0.035, height: side * 0.26).offset(y: -side * 0.13)
                .rotationEffect(.degrees(offset > 0 ? 90 : offset < 0 ? -90 : 0))
            Capsule().fill(handColor).frame(width: side * 0.06, height: side * 0.17).offset(y: -side * 0.085)
            Circle().fill(handColor).frame(width: side * 0.09, height: side * 0.09)
        }
    }
}
