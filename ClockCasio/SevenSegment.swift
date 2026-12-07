import SwiftUI

/// One LCD digit drawn as seven segments; unlit segments stay faintly visible,
/// as on a real liquid-crystal display.
struct SevenSegmentDigit: View {
    let digit: Int
    var on = Color(red: 0.10, green: 0.12, blue: 0.10)
    var off = Color.black.opacity(0.06)
    /// Segment thickness as a fraction of the digit width.
    var thickness: CGFloat = 0.2

    // Segments a...g for each digit 0...9.
    private static let map: [[Bool]] = [
        [true, true, true, true, true, true, false],
        [false, true, true, false, false, false, false],
        [true, true, false, true, true, false, true],
        [true, true, true, true, false, false, true],
        [false, true, true, false, false, true, true],
        [true, false, true, true, false, true, true],
        [true, false, true, true, true, true, true],
        [true, true, true, false, false, false, false],
        [true, true, true, true, true, true, true],
        [true, true, true, true, false, true, true],
    ]

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let t = w * thickness, gap = t * 0.12, half = h / 2
            let lit = Self.map[max(0, min(9, digit))]
            func horizontal(_ y: CGFloat) -> Path {
                var p = Path()
                let x0 = t * 0.5 + gap, x1 = w - t * 0.5 - gap
                p.move(to: CGPoint(x: x0, y: y))
                p.addLine(to: CGPoint(x: x0 + t / 2, y: y - t / 2))
                p.addLine(to: CGPoint(x: x1 - t / 2, y: y - t / 2))
                p.addLine(to: CGPoint(x: x1, y: y))
                p.addLine(to: CGPoint(x: x1 - t / 2, y: y + t / 2))
                p.addLine(to: CGPoint(x: x0 + t / 2, y: y + t / 2))
                p.closeSubpath()
                return p
            }
            func vertical(_ x: CGFloat, _ y0: CGFloat, _ y1: CGFloat) -> Path {
                var p = Path()
                let a = y0 + gap, b = y1 - gap
                p.move(to: CGPoint(x: x, y: a))
                p.addLine(to: CGPoint(x: x + t / 2, y: a + t / 2))
                p.addLine(to: CGPoint(x: x + t / 2, y: b - t / 2))
                p.addLine(to: CGPoint(x: x, y: b))
                p.addLine(to: CGPoint(x: x - t / 2, y: b - t / 2))
                p.addLine(to: CGPoint(x: x - t / 2, y: a + t / 2))
                p.closeSubpath()
                return p
            }
            let top = t / 2, bottom = h - t / 2, left = t / 2, right = w - t / 2
            let paths = [
                horizontal(top),                 // a
                vertical(right, top, half),      // b
                vertical(right, half, bottom),   // c
                horizontal(bottom),              // d
                vertical(left, half, bottom),    // e
                vertical(left, top, half),       // f
                horizontal(half),                // g
            ]
            for (i, p) in paths.enumerated() {
                ctx.fill(p, with: .color(lit[i] ? on : off))
            }
        }
    }
}

/// The LCD content: big HH:MM and smaller seconds, like a retro digital watch.
struct LCDTime: View {
    let count: Int
    let seconds: Int
    let unit: CGFloat

    /// The last two counter digits turn faintly green from 37 up, faintly red
    /// from 25 down and dark yellow in between, echoing the +37 and -25 readings on the dial.
    private var minutes: Int { count % 100 }
    private let highlighted = true
    private var minuteColor: Color {
        // 30 is the default value: plain black marks it.
        if minutes == 30 { return Color(red: 0.10, green: 0.12, blue: 0.10) }
        if minutes >= 37 { return Color(red: 0.05, green: 0.27, blue: 0.10) }
        if minutes <= 25 { return Color(red: 0.42, green: 0.08, blue: 0.08) }
        return Color(red: 0.38, green: 0.31, blue: 0.02)
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: unit * 1.6) {
            big(count / 1000 % 10)
            big(count / 100 % 10)
            VStack(spacing: unit * 4) {
                dot; dot
            }
            .frame(height: unit * 20)
            big(count / 10 % 10, minuteColor, highlighted)
            big(count % 10, minuteColor, highlighted)
            small(seconds / 10 % 10)
            small(seconds % 10)
        }
    }

    private var dot: some View {
        Rectangle().fill(Color(red: 0.10, green: 0.12, blue: 0.10)).frame(width: unit * 2, height: unit * 2)
    }
    private func big(_ d: Int, _ color: Color = Color(red: 0.10, green: 0.12, blue: 0.10), _ bold: Bool = false) -> some View {
        SevenSegmentDigit(digit: d, on: color, thickness: bold ? 0.25 : 0.2).frame(width: unit * 11, height: unit * 20)
    }
    private func small(_ d: Int) -> some View { SevenSegmentDigit(digit: d).frame(width: unit * 7, height: unit * 12.5) }
}
