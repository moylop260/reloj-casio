import SwiftUI

/// A face that tells at a glance how the counter is doing, on the usual scale
/// of mood faces: neutral near the start, three sadder stages below it and
/// three happier stages above it.
struct MoodFace: View {
    /// Counts above (positive) or below (negative) the starting value.
    let offset: Int
    let side: CGFloat

    private var face: String {
        if offset <= -15 { return "\u{1F62D}" }  // crying loudly
        if offset <= -10 { return "\u{1F622}" }  // crying
        if offset <= -5 { return "\u{1F641}" }   // slightly frowning
        if offset >= 18 { return "\u{1F911}" }   // money-mouth, dollar eyes
        if offset >= 14 { return "\u{1F604}" }   // grinning
        if offset >= 7 { return "\u{1F642}" }    // slightly smiling
        return "\u{1F610}"                       // neutral
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
                .fill(LinearGradient(colors: [.white, Color(red: 0.88, green: 0.90, blue: 0.94)], startPoint: .top, endPoint: .bottom))
            Text(face).font(.system(size: side * 0.7)).fixedSize()
        }
        .frame(width: side, height: side)
    }
}
