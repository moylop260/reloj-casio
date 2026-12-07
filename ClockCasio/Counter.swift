import SwiftUI

/// The tally the whole app is about. It starts at `initialValue`, moves one
/// count per swipe and survives closing the app.
final class Counter: ObservableObject {
    static let initialValue = 1830
    private static let key = "count"

    @Published private(set) var count = UserDefaults.standard.object(forKey: Counter.key) as? Int ?? Counter.initialValue
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    /// Counts above (positive) or below (negative) the starting value.
    var offset: Int { count - Self.initialValue }

    /// One swipe: moves the count and confirms it with a light tap.
    func step(_ delta: Int) {
        set(count + delta)
        haptic.impactOccurred(intensity: 0.4)
        haptic.prepare()
    }

    func reset() { set(Self.initialValue) }

    private func set(_ value: Int) {
        count = min(9999, max(0, value))
        UserDefaults.standard.set(count, forKey: Self.key)
    }
}
