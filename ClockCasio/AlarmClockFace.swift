import SwiftUI

/// A small clock for one alarm, zoomed in on the part that matters: the span
/// between two hours, tinted and numbered. The rest of the dial is cropped by
/// the icon, and a bell sits on the centre of the clock.
struct AlarmClockFace: View {
    /// The ring is tinted clockwise from this hour to `toHour`.
    let fromHour: Int
    let toHour: Int
    let color: Color
    let textColor: Color
    var upsideDownBell = false
    let side: CGFloat

    /// Ring radius and width, as fractions of the diameter of the dial.
    private static let radius: CGFloat = 0.365
    private static let band: CGFloat = 0.21
    private var span: Int { (toHour - fromHour + 12) % 12 }

    private func point(_ hour: Double) -> CGPoint {
        let angle = (hour * 30 - 90) * .pi / 180
        return CGPoint(x: Self.radius * cos(angle), y: Self.radius * sin(angle))
    }

    /// The box around the tinted span, in dial diameters from its centre.
    private var spanBox: CGRect {
        let points = stride(from: 0.0, through: Double(span), by: 0.25).map { point(Double(fromHour) + $0) }
        let xs = points.map(\.x), ys = points.map(\.y)
        return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
            .insetBy(dx: -Self.band / 2, dy: -Self.band / 2)
    }

    var body: some View {
        let box = spanBox
        // The dial is as large as it can be with the whole span inside the icon.
        let dial = side * 0.93 / max(box.width, box.height)
        let radius = dial * Self.radius, band = dial * Self.band
        ZStack {
            Circle().stroke(Color.black.opacity(0.08), lineWidth: band)
                .frame(width: radius * 2, height: radius * 2)
            // Three o'clock is angle zero; each hour is 30 degrees clockwise.
            Circle().trim(from: 0, to: CGFloat(span) / 12)
                .stroke(color.opacity(0.9), style: StrokeStyle(lineWidth: band, lineCap: .round))
                .frame(width: radius * 2, height: radius * 2)
                .rotationEffect(.degrees(Double(fromHour) * 30 - 90))
            ForEach(0...span, id: \.self) { step in
                let hour = (fromHour + step - 1) % 12 + 1
                let at = point(Double(hour))
                Text("\(hour)")
                    .font(.system(size: dial * 0.18, weight: .heavy).width(.condensed))
                    .foregroundColor(.white)
                    .offset(x: dial * at.x, y: dial * at.y)
            }
            Image(systemName: "bell.fill").font(.system(size: dial * 0.17)).foregroundColor(textColor)
                .scaleEffect(y: upsideDownBell ? -1 : 1)
        }
        .offset(x: -dial * box.midX, y: -dial * box.midY)
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: side * 0.235, style: .continuous))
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
            // How far the counter is from the start, in the half of the dial
            // the hands never cross.
            Text("\(abs(offset))")
                .font(.system(size: side * 0.3, weight: .heavy).width(.condensed))
                .foregroundColor(handColor)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(width: side * 0.36, height: side * 0.25)
                .offset(y: side * 0.175)
        }
    }
}
