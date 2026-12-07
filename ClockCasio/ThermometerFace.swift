import SwiftUI

/// The counter as a thermometer whose zero sits halfway up the tube. Each
/// count above the starting value raises the column one step over the
/// middle, in red, and each count below it lowers the column one step under
/// the middle, in blue. Past twelve counts the column starts again from the
/// middle in a darker shade. The distance from the start is written next to
/// it as degrees without a sign.
struct ThermometerFace: View {
    /// Counts above (positive) or below (negative) the starting value.
    let offset: Int
    let side: CGFloat

    /// Counts from the middle of the tube to either end.
    private static let range = 12
    /// How much darker the column gets on the first, second and later turns.
    private static let darkness: [Double] = [0, 0.4, 0.7]

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    /// Full turns of the scale already completed, and the counts of the
    /// current turn (1 to 12 once the counter has left the start).
    private var laps: Int { max(abs(offset) - 1, 0) / Self.range }
    private var steps: Int { abs(offset) - laps * Self.range }

    /// As on a thermometer: red above the start, blue below it.
    private var color: Color {
        if offset == 0 { return ink.opacity(0.75) }
        let keep = 1 - Self.darkness[min(laps, 2)]
        return offset > 0
            ? Color(red: 0.85 * keep, green: 0.13 * keep, blue: 0.13 * keep)
            : Color(red: 0.10 * keep, green: 0.40 * keep, blue: 0.92 * keep)
    }

    // The tube, in units of the side from the centre of the icon.
    private var tubeX: CGFloat { -side * 0.25 }
    private var tubeWidth: CGFloat { side * 0.15 }
    private var top: CGFloat { -side * 0.36 }
    private var bottom: CGFloat { side * 0.12 }
    private var middle: CGFloat { (top + bottom) / 2 }
    private var bulbY: CGFloat { side * 0.27 }
    private var bulb: CGFloat { side * 0.27 }

    /// Where the column ends: the middle at the start, the top at twelve
    /// above it and the bottom at twelve below it.
    private var level: CGFloat {
        middle - (offset > 0 ? 1 : -1) * CGFloat(steps) / CGFloat(Self.range) * (bottom - top) / 2
    }

    var body: some View {
        ZStack {
            // The glass.
            Capsule().fill(Color.white.opacity(0.9))
                .frame(width: tubeWidth, height: bulbY - top + tubeWidth / 2)
                .offset(x: tubeX, y: (bulbY + top - tubeWidth / 2) / 2)
            Circle().fill(Color.white.opacity(0.9)).frame(width: bulb, height: bulb).offset(x: tubeX, y: bulbY)
            // The column, from the bulb up to the level.
            Circle().fill(color).frame(width: bulb * 0.74, height: bulb * 0.74).offset(x: tubeX, y: bulbY)
            Capsule().fill(color)
                .frame(width: tubeWidth * 0.5, height: bulbY - level + tubeWidth * 0.25)
                .offset(x: tubeX, y: (bulbY + level - tubeWidth * 0.25) / 2)
            // The scale: a long mark at zero and short ones every three counts.
            ForEach(-4...4, id: \.self) { mark in
                Rectangle().fill(ink.opacity(mark == 0 ? 1 : 0.55))
                    .frame(width: side * (mark == 0 ? 0.1 : 0.05), height: side * (mark == 0 ? 0.022 : 0.012))
                    .offset(x: tubeX + tubeWidth / 2 + side * (mark == 0 ? 0.065 : 0.04),
                            y: middle - CGFloat(mark) / 4 * (bottom - top) / 2)
            }
            Text("\(abs(offset))\u{B0}")
                .font(.system(size: side * 0.46, weight: .heavy).width(.condensed))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(width: side * 0.52, height: side * 0.5)
                .offset(x: side * 0.2)
        }
    }
}
