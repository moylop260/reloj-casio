import SwiftUI

/// The factor of the counter: its distance from the start divided by a
/// divisor, written large.
struct FactorFace: View {
    let factor: Int
    let side: CGFloat

    /// The offset over the divisor, rounded to the nearest whole number,
    /// with an exact half going towards zero: 0.6 is 1 and 0.5 is 0.
    static func factor(offset: Int, divisor: Int) -> Int {
        let magnitude = Int((Double(abs(offset)) / Double(max(divisor, 1)) - 0.5).rounded(.up))
        return offset < 0 ? -magnitude : magnitude
    }

    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
                .fill(LinearGradient(colors: [.white, Color(red: 0.88, green: 0.90, blue: 0.94)], startPoint: .top, endPoint: .bottom))
            Text(factor < 0 ? "\u{2212}\(-factor)" : "\(factor)")
                .font(.system(size: side * 0.72, weight: .heavy).width(.condensed))
                .foregroundColor(ink)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .frame(width: side * 0.84, height: side * 0.8)
        }
        .frame(width: side, height: side)
    }
}
