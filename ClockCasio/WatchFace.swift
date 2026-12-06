import SwiftUI

/// A retro digital-watch body around the LCD.
struct WatchFace: View {
    let count: Int
    let seconds: Int
    /// Full width available; every measure derives from it.
    let width: CGFloat

    private var u: CGFloat { width / 100 }
    private let lcd = Color(red: 0.71, green: 0.75, blue: 0.64)
    private let resin = Color(red: 0.11, green: 0.11, blue: 0.12)
    private let accent = Color(red: 0.16, green: 0.42, blue: 0.80)

    var body: some View {
        VStack(spacing: u * 2.5) {
            HStack {
                Text("CASIO").font(.system(size: u * 6.5, weight: .heavy)).foregroundColor(.white)
                Spacer()
                Text("F-91W").font(.system(size: u * 4, weight: .semibold)).foregroundColor(.white.opacity(0.85))
            }
            HStack {
                label("LIGHT")
                Spacer()
                Text("ALARM CHRONOGRAPH").font(.system(size: u * 3, weight: .semibold)).foregroundColor(accent)
                Spacer()
                label("MODE")
            }
            VStack(alignment: .leading, spacing: u * 2) {
                Text("UTC").font(.system(size: u * 4, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.10, green: 0.12, blue: 0.10))
                LCDTime(count: count, seconds: seconds, unit: u)
            }
            .padding(u * 4)
            .background(lcd)
            .cornerRadius(u * 1.5)
            .overlay(RoundedRectangle(cornerRadius: u * 1.5).stroke(accent, lineWidth: u * 0.8))
            HStack {
                Text("WATER").foregroundColor(accent)
                Text("WR").foregroundColor(.red)
                Text("RESIST").foregroundColor(accent)
                Spacer()
                label("ALARM ON·OFF/24HR")
            }
            .font(.system(size: u * 3.2, weight: .bold))
        }
        .padding(u * 5)
        .background(resin)
        .cornerRadius(u * 9)
        .overlay(RoundedRectangle(cornerRadius: u * 9).stroke(Color.white.opacity(0.18), lineWidth: u * 0.5))
    }

    private func label(_ s: String) -> some View {
        Text(s).font(.system(size: u * 2.6, weight: .semibold)).foregroundColor(.white.opacity(0.7))
    }
}
