import ActivityKit
import SwiftUI
import WidgetKit

@main
struct ClockCasioWidgetBundle: WidgetBundle {
    var body: some Widget { CounterLiveActivity() }
}

/// "18:00:" followed by a seconds field the system animates on its own.
/// The seconds are a timer text ("0:07") clipped down to its last two digits.
struct ClockText: View {
    let state: CounterAttributes.ContentState
    let font: Font
    /// Smaller font for the "h" unit after the time.
    let unitFont: Font

    private var minutes: Int { state.count % 100 }

    /// Same thresholds as the watch face in the app, in brighter shades so
    /// they stay readable on the island's black background.
    private var minuteColor: Color {
        // 30 is the default value: plain white marks it (black in the app).
        if minutes == 30 { return .white }
        if minutes >= 37 { return Color(red: 0.25, green: 0.85, blue: 0.35) }
        if minutes <= 25 { return Color(red: 1.0, green: 0.30, blue: 0.28) }
        return Color(red: 0.95, green: 0.80, blue: 0.20)
    }

    var body: some View {
        HStack(spacing: 0) {
            Text(String(format: "%02d", state.count / 100))
            Text(":")
            Text(String(format: "%02d", minutes)).foregroundColor(minuteColor)
            Text(":")
            Text("00").hidden()
                .overlay(alignment: .trailing) {
                    Text(timerInterval: state.secondsBase...state.secondsBase.addingTimeInterval(36000), countsDown: false)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 200, alignment: .trailing)
                }
                .clipped()
            Text(" h").font(unitFont).foregroundColor(.white.opacity(0.8))
        }
        .font(font.monospacedDigit())
        .lineLimit(1)
        .fixedSize()
    }
}

struct CounterLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CounterAttributes.self) { ctx in
            ClockText(state: ctx.state, font: .system(size: 56, weight: .bold), unitFont: .system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    HStack(spacing: 10) {
                        Image(systemName: "stopwatch.fill").font(.system(size: 30)).foregroundColor(.orange)
                        ClockText(state: ctx.state, font: .system(size: 40, weight: .bold), unitFont: .system(size: 18, weight: .bold))
                    }
                }
            } compactLeading: {
                // Left empty on purpose: content here pushes the system clock
                // out of the status bar.
                EmptyView()
            } compactTrailing: {
                // Same glyph and tint the system stopwatch uses in the island.
                HStack(spacing: 3) {
                    Image(systemName: "stopwatch.fill").font(.system(size: 12)).foregroundColor(.orange)
                    ClockText(state: ctx.state, font: .system(size: 13, weight: .bold), unitFont: .system(size: 9, weight: .bold))
                }
                .fixedSize()
            } minimal: {
                Text(String(format: "%02d:%02d", ctx.state.count / 100, ctx.state.count % 100))
                    .font(.system(size: 11, weight: .bold).monospacedDigit())
            }
        }
    }
}
