import SwiftUI

/// A face that tells at a glance how the counter is doing, on a scale that
/// runs from cold to hot like the thermometer next to it: four stages of
/// feeling worse below zero, down to freezing, and four stages of warming up
/// from zero, up to boiling over. It follows the factor of the counter, not
/// the counter itself. A row of stars counts the points gone into the
/// current mood.
struct MoodFace: View {
    /// The factor of the counter, positive or negative.
    let offset: Int
    let side: CGFloat

    /// Where each mood starts, from the worst to the best, with its face.
    private static let stages: [(from: Int, face: String)] = [
        (Int.min, "\u{1F976}"),       // cold face, blue
        (-3, "\u{1F628}"),            // fearful
        (-2, "\u{1F927}"),            // sneezing
        (-1, "\u{1F637}"),            // medical mask
        (0, "\u{1F642}"),             // slightly smiling
        (2, "\u{263A}\u{FE0F}"),      // smiling, blushing
        (3, "\u{1F975}"),             // hot face
        (5, "\u{1F92C}"),             // red, with symbols on the mouth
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

    /// Behind the face: green above zero, red below it, white at zero.
    private var background: [Color] {
        if offset > 0 { return [Color(red: 0.36, green: 0.80, blue: 0.40), Color(red: 0.13, green: 0.60, blue: 0.24)] }
        if offset < 0 { return [Color(red: 0.95, green: 0.38, blue: 0.34), Color(red: 0.80, green: 0.16, blue: 0.16)] }
        return [.white, Color(red: 0.88, green: 0.90, blue: 0.94)]
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
                .fill(LinearGradient(colors: background, startPoint: .top, endPoint: .bottom))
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
