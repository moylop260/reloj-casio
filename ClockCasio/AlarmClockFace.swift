import SwiftUI

/// A small clock for one alarm: the hour numbers in a ring, the span between
/// two hours tinted, and the alarm time in digits in the middle.
struct AlarmClockFace: View {
    let time: String
    let period: String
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
            VStack(spacing: -side * 0.01) {
                Image(systemName: "bell.fill").font(.system(size: side * 0.10)).foregroundColor(ink)
                    .scaleEffect(y: upsideDownBell ? -1 : 1)
                Text(time).font(.system(size: side * 0.19, weight: .heavy, design: .monospaced)).foregroundColor(textColor)
                Text(period).font(.system(size: side * 0.10, weight: .heavy)).foregroundColor(textColor)
            }
            .lineLimit(1).fixedSize()
        }
    }
}
