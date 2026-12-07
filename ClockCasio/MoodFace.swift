import SwiftUI

/// A face that tells at a glance how far the counter has gone: a skull when
/// it is well below the start, an angel when it is well above it, and nothing
/// in between. Each has three stages.
struct MoodFace: View {
    /// Counts above (positive) or below (negative) the starting value.
    let offset: Int
    let side: CGFloat

    /// Whether the counter is far enough from the start to show a face.
    static func isVisible(_ offset: Int) -> Bool { offset <= -5 || offset >= 7 }

    private var glyph: CGFloat { side * 0.7 }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
                .fill(offset < 0 ? Color(red: 0.10, green: 0.10, blue: 0.12) : Color(red: 0.80, green: 0.91, blue: 1.0))
            if offset <= -15 {
                // Bleeding skull: blood runs from the eyes.
                emoji("\u{1F480}")
                emoji("\u{1FA78}", scale: 0.3).offset(x: -side * 0.13, y: side * 0.1)
                emoji("\u{1FA78}", scale: 0.3).offset(x: side * 0.13, y: side * 0.1)
                emoji("\u{1FA78}", scale: 0.22).offset(x: -side * 0.15, y: side * 0.3)
            } else if offset <= -10 {
                // Red skull.
                emoji("\u{1F480}").colorMultiply(Color(red: 1.0, green: 0.25, blue: 0.22))
            } else if offset <= -5 {
                // White skull.
                emoji("\u{1F480}")
            } else if offset >= 18 {
                // Laughing angel: a laughing face under a halo.
                emoji("\u{1F606}", scale: 0.85).offset(y: side * 0.06)
                Ellipse().stroke(Color(red: 0.25, green: 0.62, blue: 1.0), lineWidth: side * 0.05)
                    .frame(width: side * 0.5, height: side * 0.16)
                    .offset(y: -side * 0.3)
            } else if offset >= 14 {
                // Green angel.
                emoji("\u{1F607}").colorMultiply(Color(red: 0.35, green: 1.0, blue: 0.35))
            } else if offset >= 7 {
                // Angel.
                emoji("\u{1F607}")
            }
        }
        .frame(width: side, height: side)
    }

    private func emoji(_ text: String, scale: CGFloat = 1) -> some View {
        Text(text).font(.system(size: glyph * scale)).fixedSize()
    }
}
