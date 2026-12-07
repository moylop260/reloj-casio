import SwiftUI

struct ContentView: View {
    @StateObject private var counter = VolumeCounter()
    @Environment(\.scenePhase) private var phase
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
        GeometryReader { geo in
            WatchFace(count: counter.count, seconds: counter.seconds, width: geo.size.width - 24,
                      onHide: { hidden = true },
                      onPower: { counter.shutdown() },
                      onReset: { counter.reset(); UINotificationFeedbackGenerator().notificationOccurred(.success) })
                .frame(width: geo.size.width - 24)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }

    // MARK: Hidden mode

    private var hiddenMode: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Image("Background").resizable().interpolation(.high).scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
                SimulatedIsland(count: counter.count, seconds: counter.seconds)
                    .scaleEffect(pulse ? 1.25 : 1, anchor: .top)
                    .frame(width: geo.size.width, alignment: .center)
                    .padding(.top, 11)
                casioIcon(in: geo.size)
                // The first three dock icons of the picture are the controls,
                // in the order of the HIDE, WR and RESET labels of the dial.
                // Each keeps its own artwork and gets a small corner badge.
                dockControl("eye.fill", glyph: Self.green, fill: .white, column: 0, in: geo.size) { hidden = false }
                dockControl("power", glyph: .white, fill: Self.red, column: 1, in: geo.size) { counter.shutdown() }
                dockControl("arrow.counterclockwise", glyph: Self.blue, fill: .white, column: 2, in: geo.size) {
                    counter.reset()
                    // A double tap in the hand and a bounce of the island tell
                    // the reset apart from a normal count.
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation(.easeOut(duration: 0.15)) { pulse = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) { pulse = false }
                    }
                }
            }
        }
        .ignoresSafeArea()
    }

    private static let green = Color(red: 0.10, green: 0.68, blue: 0.25)
    private static let red = Color(red: 0.98, green: 0.23, blue: 0.19)
    private static let blue = Color(red: 0.10, green: 0.50, blue: 0.95)

    // Geometry of the bundled picture, as fractions of its width and height.
    private static let pictureRatio: CGFloat = 1320.0 / 2868.0
    private static let emptySlot = CGPoint(x: 0.8426, y: 0.702)
    private static let emptySlotLabelY: CGFloat = 0.754
    private static let dockIconX: [CGFloat] = [0.1716, 0.3898, 0.6091]
    private static let dockIconY: CGFloat = 0.9205
    private static let dockIconSide: CGFloat = 0.154      // of the width
    private static let badgeOffsetX: CGFloat = 0.0673     // of the width, from the icon centre
    private static let badgeY: CGFloat = 0.8875
    private static let badgeSide: CGFloat = 0.072         // of the width

    /// The app's own icon and name, drawn in the empty slot at the end of the
    /// last row of the picture. It is decoration only and does nothing.
    private func casioIcon(in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        return ZStack {
            Image("CasioIcon").resizable().interpolation(.high)
                .frame(width: side, height: side)
                .clipShape(RoundedRectangle(cornerRadius: side * 0.235, style: .continuous))
                .position(x: left + scale * Self.emptySlot.x, y: top + pictureHeight * Self.emptySlot.y)
            Text("Reloj Casio")
                .font(.system(size: scale * 0.0315, weight: .regular))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.35), radius: 2)
                .fixedSize()
                .position(x: left + scale * Self.emptySlot.x, y: top + pictureHeight * Self.emptySlotLabelY)
        }
        .allowsHitTesting(false)
    }

    /// A tappable dock icon of the picture with a notification-style badge
    /// on its top-right corner, where iOS draws the unread count.
    private func dockControl(_ symbol: String, glyph: Color, fill: Color, column: Int, in size: CGSize,
                             action: @escaping () -> Void) -> some View {
        // The picture is scaled to fill and centred, like the Image above.
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let iconX = left + scale * Self.dockIconX[column]
        let iconY = top + pictureHeight * Self.dockIconY
        let side = scale * Self.dockIconSide
        let badge = scale * Self.badgeSide
        return ZStack {
            Color.clear
                .frame(width: side * 1.25, height: side * 1.35)
                .contentShape(Rectangle())
                .onTapGesture(perform: action)
                .position(x: iconX, y: iconY)
            Circle().fill(fill)
                .frame(width: badge, height: badge)
                .shadow(color: .black.opacity(0.25), radius: 1.5, y: 1)
                .overlay(Image(systemName: symbol).font(.system(size: badge * 0.56, weight: .bold)).foregroundColor(glyph))
                .position(x: iconX + scale * Self.badgeOffsetX, y: top + pictureHeight * Self.badgeY)
                .allowsHitTesting(false)
        }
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
