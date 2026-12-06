import ActivityKit
import Foundation

struct CounterAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var count: Int
        /// Instant at which the seconds hand read "00". The widget renders the
        /// seconds itself from this date, so no per-second update is needed.
        var secondsBase: Date
    }
}
