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
                .stroke(color.opacity(0.75), style: StrokeStyle(lineWidth: side * 0.15, lineCap: .round))
                .frame(width: radius * 2, height: radius * 2)
                .rotationEffect(.degrees(Double(fromHour) * 30 - 90))
            ForEach(1...12, id: \.self) { hour in
                let angle = (Double(hour) * 30 - 90) * .pi / 180
                Text("\(hour)")
                    .font(.system(size: side * 0.095, weight: .heavy))
                    .foregroundColor(ink)
                    .offset(x: radius * CGFloat(cos(angle)), y: radius * CGFloat(sin(angle)))
            }
            Image(systemName: "bell.fill").font(.system(size: side * 0.22)).foregroundColor(textColor)
                .scaleEffect(y: upsideDownBell ? -1 : 1)
        }
    }
}

/// The counter as a clock that always reads twelve o'clock. Each count above
/// the starting value tints one more hour of the ring clockwise from twelve,
/// and each count below it one more hour anticlockwise.
struct CounterClockFace: View {
    /// Counts above (positive) or below (negative) the starting value.
    let offset: Int
    let side: CGFloat

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private var radius: CGFloat { side * 0.385 }
    private var hours: CGFloat { CGFloat(min(abs(offset), 12)) }

    /// Yellow near the start; green from 7 up; red from 5 down.
    private var color: Color {
        if offset >= 7 { return Color(red: 0.05, green: 0.50, blue: 0.15) }
        if offset <= -5 { return Color(red: 0.85, green: 0.15, blue: 0.15) }
        return Color(red: 0.88, green: 0.66, blue: 0.0)
    }

    var body: some View {
        ZStack {
            Circle().stroke(Color.black.opacity(0.08), lineWidth: side * 0.15)
                .frame(width: radius * 2, height: radius * 2)
            if offset != 0 {
                // The trim starts at three o'clock, so turn it back to twelve.
                Circle()
                    .trim(from: offset > 0 ? 0 : 1 - hours / 12, to: offset > 0 ? hours / 12 : 1)
                    .stroke(color.opacity(0.8), style: StrokeStyle(lineWidth: side * 0.15, lineCap: .round))
                    .frame(width: radius * 2, height: radius * 2)
                    .rotationEffect(.degrees(-90))
            }
            ForEach(1...12, id: \.self) { hour in
                let angle = (Double(hour) * 30 - 90) * .pi / 180
                Text("\(hour)")
                    .font(.system(size: side * 0.095, weight: .heavy))
                    .foregroundColor(ink)
                    .offset(x: radius * CGFloat(cos(angle)), y: radius * CGFloat(sin(angle)))
            }
            // Both hands on twelve.
            Capsule().fill(ink).frame(width: side * 0.035, height: side * 0.26).offset(y: -side * 0.13)
            Capsule().fill(ink).frame(width: side * 0.06, height: side * 0.17).offset(y: -side * 0.085)
            Circle().fill(ink).frame(width: side * 0.09, height: side * 0.09)
        }
    }
}
