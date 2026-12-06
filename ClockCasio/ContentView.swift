import SwiftUI

struct ContentView: View {
    @StateObject private var counter = VolumeCounter()
    @Environment(\.scenePhase) private var phase

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            GeometryReader { geo in
                WatchFace(count: counter.count, seconds: counter.seconds, width: geo.size.width - 24)
                    .frame(width: geo.size.width - 24)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.44)
            }
            VStack {
                Spacer()
                HStack(spacing: 40) {
                    Button { counter.reset(); UIImpactFeedbackGenerator(style: .light).impactOccurred() } label: { icon("arrow.counterclockwise", .white) }
                    Button { counter.shutdown() } label: { icon("power", .red) }
                }
                .padding(.bottom, 40)
            }
            HiddenVolumeView(view: counter.volumeView).frame(width: 1, height: 1).opacity(0.01)
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 30).onEnded { g in
            let dy = g.translation.height
            guard abs(dy) > abs(g.translation.width) else { return }
            counter.step(dy < 0 ? 1 : -1)
        })
        .onAppear {
            counter.start()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onChange(of: phase) { p in
            if p == .active { UIApplication.shared.isIdleTimerDisabled = true }
        }
    }

    private func icon(_ name: String, _ color: Color) -> some View {
        Image(systemName: name)
            .font(.system(size: 30, weight: .bold))
            .foregroundColor(color)
            .frame(width: 70, height: 70)
            .background(Color.white.opacity(0.12))
            .clipShape(Circle())
    }
}
