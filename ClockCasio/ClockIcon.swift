import SwiftUI

/// A home-screen clock icon in the usual style: a white dial on black that
/// shows the time of day. Its thin red seconds hand does not run: it shows
/// `offset`, two seconds for each unit, so it rests on 12 at zero, sits on
/// the 2 at +5 and on the 10 at -5, and is back on 12 after thirty units.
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
        let seconds = Double((offset % 30 + 30) % 30) * 2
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
