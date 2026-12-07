import SwiftUI
import UIKit

/// The tally: one count per swipe, kept across launches.
///
/// Next to it runs a divisor that wears down as the tally is used: it starts
/// at `initialDivisor` on every reset and loses one for every
/// `movesPerDivisorStep` swipes, in either direction, down to one. The
/// distance of the tally from its start divided by it is the `factor`.
final class Counter: ObservableObject {
    static let initialValue = 1830
    static let initialDivisor = 6
    /// 52 swipes plus one more for every five of them, about 20% on top.
    static let movesPerDivisorStep = 52 + 52 / 5

    private static let key = "count"
    private static let divisorKey = "divisor"
    private static let movesKey = "moves"

    @Published private(set) var count = UserDefaults.standard.object(forKey: Counter.key) as? Int ?? Counter.initialValue
    @Published private(set) var divisor = UserDefaults.standard.object(forKey: Counter.divisorKey) as? Int ?? Counter.initialDivisor
    /// Swipes since the divisor last changed.
    @Published private(set) var moves = UserDefaults.standard.integer(forKey: Counter.movesKey)
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    /// Counts above (positive) or below (negative) the starting value.
    var offset: Int { count - Self.initialValue }

    var factor: Int { FactorFace.factor(offset: offset, divisor: divisor) }

    /// Swipes left before the divisor is used up: `movesPerDivisorStep` for
    /// each unit of it, less the ones already made.
    var swipesLeft: Int { divisor * Self.movesPerDivisorStep - moves }

    func step(_ delta: Int) {
        set(count + delta)
        moves = min(moves + 1, Self.movesPerDivisorStep)
        if moves == Self.movesPerDivisorStep, divisor > 1 {
            moves = 0
            divisor -= 1
        }
        saveDivisor()
        haptic.impactOccurred(intensity: 0.4)
        haptic.prepare()
    }

    func reset() {
        set(Self.initialValue)
        setDivisor(Self.initialDivisor)
    }

    /// Puts the divisor at a value of the user's choice, leaving the tally
    /// alone. The swipes towards its next step start over.
    func setDivisor(_ value: Int) {
        divisor = max(value, 1)
        moves = 0
        saveDivisor()
    }

    private func set(_ value: Int) {
        count = min(9999, max(0, value))
        UserDefaults.standard.set(count, forKey: Self.key)
    }

    private func saveDivisor() {
        UserDefaults.standard.set(divisor, forKey: Self.divisorKey)
        UserDefaults.standard.set(moves, forKey: Self.movesKey)
    }
}
