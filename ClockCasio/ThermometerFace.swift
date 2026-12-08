import SwiftUI

/// A plain thermometer for the icon that resets the counter: its column
/// stands still at the zero mark, halfway up the tube, and tells nothing.
struct ThermometerFace: View {
    let side: CGFloat

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)

    // The tube, in units of the side from the centre of the icon.
    private var tubeX: CGFloat { -side * 0.04 }
    private var tubeWidth: CGFloat { side * 0.15 }
    private var top: CGFloat { -side * 0.36 }
    private var bottom: CGFloat { side * 0.12 }
    private var middle: CGFloat { (top + bottom) / 2 }
    private var bulbY: CGFloat { side * 0.27 }
    private var bulb: CGFloat { side * 0.27 }

    var body: some View {
        ZStack {
            // The glass.
            Capsule().fill(Color.white.opacity(0.9))
                .frame(width: tubeWidth, height: bulbY - top + tubeWidth / 2)
                .offset(x: tubeX, y: (bulbY + top - tubeWidth / 2) / 2)
            Circle().fill(Color.white.opacity(0.9)).frame(width: bulb, height: bulb).offset(x: tubeX, y: bulbY)
            // The column, from the bulb up to the middle.
            Circle().fill(ink).frame(width: bulb * 0.74, height: bulb * 0.74).offset(x: tubeX, y: bulbY)
            Capsule().fill(ink)
                .frame(width: tubeWidth * 0.5, height: bulbY - middle + tubeWidth * 0.25)
                .offset(x: tubeX, y: (bulbY + middle - tubeWidth * 0.25) / 2)
            // The scale: a long mark at zero and short ones around it.
            ForEach(-4...4, id: \.self) { mark in
                Rectangle().fill(ink.opacity(mark == 0 ? 1 : 0.55))
                    .frame(width: side * (mark == 0 ? 0.1 : 0.05), height: side * (mark == 0 ? 0.022 : 0.012))
                    .offset(x: tubeX + tubeWidth / 2 + side * (mark == 0 ? 0.065 : 0.04),
                            y: middle - CGFloat(mark) / 4 * (bottom - top) / 2)
            }
        }
    }
}
