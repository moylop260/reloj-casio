import SwiftUI
import UIKit

/// The tally: one count per swipe, kept across launches.
///
/// Next to it runs a budget of swipes that wears down as the tally is used.
/// It starts at `swipesPerDivisorStep` for each unit of the divisor, which
/// is `initialDivisor` on every reset, and every swipe, in either direction,
/// takes one from it, plus one more for every five swipes. The divisor is
/// what is left of the budget in units of `swipesPerDivisorStep`, never
/// below one, and the distance of the tally from its start divided by it is
/// the `factor`.
final class Counter: ObservableObject {
    static let initialValue = 1830
    static let initialDivisor = 6
    static let swipesPerDivisorStep = 52

    private static let key = "count"
    private static let budgetKey = "budget"
    private static let swipesKey = "swipes"

    @Published private(set) var count = UserDefaults.standard.object(forKey: Counter.key) as? Int ?? Counter.initialValue
    /// The budget of swipes at the last reset or change of the divisor.
    @Published private var budget = UserDefaults.standard.object(forKey: Counter.budgetKey) as? Int
        ?? Counter.initialDivisor * Counter.swipesPerDivisorStep
    /// Swipes made since then.
    @Published private var swipes = UserDefaults.standard.integer(forKey: Counter.swipesKey)
    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    /// Counts above (positive) or below (negative) the starting value.
    var offset: Int { count - Self.initialValue }

    /// What is left of the budget: every five swipes weigh as six.
    var swipesLeft: Int { max(budget - swipes - swipes / 5, 0) }

    var divisor: Int { max((swipesLeft + Self.swipesPerDivisorStep - 1) / Self.swipesPerDivisorStep, 1) }

    /// The offset over the divisor, rounded to the nearest whole number,
    /// with an exact half going towards zero: 0.6 is 1 and 0.5 is 0.
    var factor: Int {
        let magnitude = Int((Double(abs(offset)) / Double(divisor) - 0.5).rounded(.up))
        return offset < 0 ? -magnitude : magnitude
    }

    /// Takes one swipe: it moves the tally by `delta`, which may be zero,
    /// and always spends budget.
    func step(_ delta: Int) {
        set(count + delta)
        if swipesLeft > 0 { swipes += 1 }
        saveBudget()
        // One tap says the tally moved. Three soft ones say it did not: the
        // swipe went sideways and only spent budget.
        if delta != 0 {
            haptic.impactOccurred(intensity: 0.8)
        } else {
            for tap in 0..<3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(tap) * 0.09) { [haptic] in
                    haptic.impactOccurred(intensity: 0.5)
                }
            }
        }
        haptic.prepare()
    }

    func reset() {
        set(Self.initialValue)
        setDivisor(Self.initialDivisor)
    }

    /// Puts the divisor at a value of the user's choice, leaving the tally
    /// alone. The budget of swipes starts over from it.
    func setDivisor(_ value: Int) {
        budget = max(value, 1) * Self.swipesPerDivisorStep
        swipes = 0
        saveBudget()
    }

    private func set(_ value: Int) {
        count = min(9999, max(0, value))
        UserDefaults.standard.set(count, forKey: Self.key)
    }

    private func saveBudget() {
        UserDefaults.standard.set(budget, forKey: Self.budgetKey)
        UserDefaults.standard.set(swipes, forKey: Self.swipesKey)
    }
}
