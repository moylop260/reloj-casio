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

    var body: some View {
        HStack(spacing: 0) {
            Text(String(format: "%02d:%02d:", state.count / 100, state.count % 100))
            Text("00").hidden()
                .overlay(alignment: .trailing) {
                    Text(timerInterval: state.secondsBase...state.secondsBase.addingTimeInterval(36000), countsDown: false)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 200, alignment: .trailing)
                }
                .clipped()
        }
        .font(font.monospacedDigit())
        .lineLimit(1)
        .fixedSize()
    }
}

struct CounterLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CounterAttributes.self) { ctx in
            ClockText(state: ctx.state, font: .system(size: 56, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding()
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    ClockText(state: ctx.state, font: .system(size: 40, weight: .bold))
                }
            } compactLeading: {
                ClockText(state: ctx.state, font: .system(size: 13, weight: .bold))
            } compactTrailing: {
                EmptyView()
            } minimal: {
                Text(String(format: "%02d:%02d", ctx.state.count / 100, ctx.state.count % 100))
                    .font(.system(size: 11, weight: .bold).monospacedDigit())
            }
        }
    }
}
