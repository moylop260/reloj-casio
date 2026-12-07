import SwiftUI

/// A face that tells at a glance how the counter is doing, on the usual scale
/// of mood faces: neutral near the start, three sadder stages below it and
/// three happier stages above it. A row of stars counts the points gone
/// into the current mood.
struct MoodFace: View {
    /// Counts above (positive) or below (negative) the starting value.
    let offset: Int
    let side: CGFloat

    /// Where each mood starts, from the saddest to the happiest, with its face.
    private static let stages: [(from: Int, face: String)] = [
        (Int.min, "\u{1F62D}"),  // crying loudly
        (-14, "\u{1F622}"),      // crying
        (-9, "\u{1F641}"),       // slightly frowning
        (-4, "\u{1F610}"),       // neutral
        (7, "\u{1F642}"),        // slightly smiling
        (14, "\u{1F604}"),       // grinning
        (18, "\u{1F911}"),       // money-mouth, dollar eyes
    ]

    private var stage: Int { Self.stages.lastIndex { offset >= $0.from }! }

    /// Points gone into the current mood, away from the start: none on the
    /// count that enters it, one more for each count after that.
    private var stars: Int {
        let entry: Int
        if offset > 0 {
            entry = max(Self.stages[stage].from, 0)
        } else {
            // Below the start a mood is entered from its upper end.
            entry = stage + 1 < Self.stages.count ? min(Self.stages[stage + 1].from - 1, 0) : 0
        }
        return min(abs(offset - entry), 10)
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
                .fill(LinearGradient(colors: [.white, Color(red: 0.88, green: 0.90, blue: 0.94)], startPoint: .top, endPoint: .bottom))
            Text(Self.stages[stage].face).font(.system(size: side * 0.62)).fixedSize()
                .offset(y: -side * 0.08)
            HStack(spacing: 0) {
                ForEach(0..<stars, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.system(size: side * min(0.13, 0.7 / CGFloat(max(stars, 1)))))
                        .foregroundColor(Color(red: 0.95, green: 0.62, blue: 0.0))
                }
            }
            .offset(y: side * 0.36)
        }
        .frame(width: side, height: side)
    }
}
