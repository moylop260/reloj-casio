import SwiftUI

struct ContentView: View {
    @StateObject private var counter = VolumeCounter()
    @Environment(\.scenePhase) private var phase
    /// Width over height of the bundled picture, and where its dock icons
    /// are centred, as fractions of the picture.
    private static let pictureRatio: CGFloat = 1272.0 / 2816.0
    private static let dockIconY: CGFloat = 0.943
    private static let phoneIconX: CGFloat = 0.138
    private static let safariIconX: CGFloat = 0.381
    private static let musicIconX: CGFloat = 0.862

    /// Hidden mode: only the bundled background picture and a simulated island.
    @State private var hidden = false
    /// Briefly true after a reset, to bounce the simulated island.
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if hidden {
                hiddenMode
            } else {
                watchMode
            }
            HiddenVolumeView(view: counter.volumeView).frame(width: 1, height: 1).opacity(0.01)
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 30).onEnded { g in
            let dy = g.translation.height
            guard abs(dy) > abs(g.translation.width) else { return }
            counter.step(dy < 0 ? 1 : -1)
        })
        // In hidden mode a long press brings the watch back.
        .onLongPressGesture(minimumDuration: 1.5) { if hidden { hidden = false } }
        // The simulated island grows over the spot of the status-bar clock.
        .statusBarHidden(hidden)
        .persistentSystemOverlays(hidden ? .hidden : .automatic)
        .defersSystemGestures(on: hidden ? .bottom : [])
        .onAppear {
            counter.start()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onChange(of: phase) { p in
            if p == .active { UIApplication.shared.isIdleTimerDisabled = true }
        }
    }

    // MARK: Watch

    private var watchMode: some View {
        ZStack {
            GeometryReader { geo in
                WatchFace(count: counter.count, seconds: counter.seconds, width: geo.size.width - 24)
                    .frame(width: geo.size.width - 24)
                    .position(x: geo.size.width / 2, y: geo.size.height * 0.44)
            }
            VStack {
                Spacer()
                HStack(spacing: 30) {
                    Button { hidden = true } label: { icon("eye.slash", .white) }
                    Button { counter.reset(); UIImpactFeedbackGenerator(style: .light).impactOccurred() } label: { icon("arrow.counterclockwise", .white) }
                    Button { counter.shutdown() } label: { icon("power", .red) }
                }
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: Hidden mode

    private var hiddenMode: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Image("Background").resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
                SimulatedIsland(count: counter.count, seconds: counter.seconds)
                    .scaleEffect(pulse ? 1.25 : 1, anchor: .top)
                    .frame(width: geo.size.width, alignment: .center)
                    .padding(.top, 11)
                // Icons painted in the picture double as buttons: an invisible
                // hit area sits right on top of each one.
                let pictureHeight = geo.size.width / Self.pictureRatio
                let dockY = pictureHeight * Self.dockIconY - (pictureHeight - geo.size.height) / 2
                // The app's own buttons, drawn over dock icons of the picture
                // in the colours of the icon each one covers.
                dockButton("eye", glyph: .white, fill: Self.green, geo.size.width, x: Self.phoneIconX, y: dockY) { hidden = false }
                dockButton("arrow.counterclockwise", glyph: Self.blue, fill: [.white, Color(white: 0.93)], geo.size.width, x: Self.safariIconX, y: dockY) {
                    counter.reset()
                    // A double tap in the hand and a bounce of the island tell
                    // the reset apart from a normal count.
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation(.easeOut(duration: 0.15)) { pulse = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) { pulse = false }
                    }
                }
                // Messages keeps its own icon and does nothing; Music is the power button.
                dockButton("power", glyph: .white, fill: Self.red, geo.size.width, x: Self.musicIconX, y: dockY) { counter.shutdown() }
            }
        }
        .ignoresSafeArea()
    }

    private static let green = [Color(red: 0.40, green: 0.90, blue: 0.45), Color(red: 0.08, green: 0.72, blue: 0.25)]
    private static let red = [Color(red: 1.0, green: 0.38, blue: 0.45), Color(red: 0.93, green: 0.14, blue: 0.24)]
    private static let blue = Color(red: 0.10, green: 0.50, blue: 0.95)

    /// A button shaped and coloured like a home-screen icon, placed exactly
    /// over one of the dock icons of the picture.
    private func dockButton(_ symbol: String, glyph: Color, fill: [Color], _ width: CGFloat, x: CGFloat, y: CGFloat,
                            action: @escaping () -> Void) -> some View {
        RoundedRectangle(cornerRadius: width * 0.038, style: .continuous)
            .fill(LinearGradient(colors: fill, startPoint: .top, endPoint: .bottom))
            .frame(width: width * 0.168, height: width * 0.168)
            // Soft shadow hugging the edge, so the button stands out slightly.
            .shadow(color: .black.opacity(0.55), radius: 3)
            .overlay(Image(systemName: symbol).font(.system(size: width * 0.085, weight: .bold)).foregroundColor(glyph))
            .padding(width * 0.015)
            .contentShape(Rectangle())
            .onTapGesture(perform: action)
            .position(x: width * x, y: y)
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

/// A black pill drawn over the real Dynamic Island cutout: a stopwatch glyph
/// and the counter, together on the left of the camera.
struct SimulatedIsland: View {
    let count: Int
    let seconds: Int

    /// Size of the hardware cutout, in points.
    private let cutout = CGSize(width: 126, height: 37)
    private var minutes: Int { count % 100 }
    private var minuteColor: Color {
        // 30 is the default value: plain white marks it (black in the app).
        if minutes == 30 { return .white }
        if minutes >= 37 { return Color(red: 0.25, green: 0.85, blue: 0.35) }
        if minutes <= 25 { return Color(red: 1.0, green: 0.30, blue: 0.28) }
        return Color(red: 0.95, green: 0.80, blue: 0.20)
    }

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 0) {
                content
                Color.clear.frame(width: cutout.width - 20, height: cutout.height)
            }
            .padding(.horizontal, 12)
            .background(Capsule().fill(Color.black))
            // Invisible counterweight so the cutout stays centred on screen
            // although the pill only grows to the left.
            content.hidden()
        }
    }

    private var content: some View {
        HStack(spacing: 3) {
            Image(systemName: "stopwatch.fill").font(.system(size: 12)).foregroundColor(.orange)
            label
        }
    }

    private var label: some View {
        HStack(spacing: 0) {
            Text(String(format: "%02d", count / 100))
            Text(":")
            Text(String(format: "%02d", minutes)).foregroundColor(minuteColor)
            Text(":")
            Text(String(format: "%02d", seconds))
            Text(" h").font(.system(size: 9, weight: .bold)).foregroundColor(.white.opacity(0.8))
        }
        .font(.system(size: 13, weight: .bold).monospacedDigit())
        .foregroundColor(.white)
        .lineLimit(1)
        .fixedSize()
    }
}
