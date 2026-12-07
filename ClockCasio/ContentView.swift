import PhotosUI
import SwiftUI

struct ContentView: View {
    @StateObject private var counter = VolumeCounter()
    @Environment(\.scenePhase) private var phase
    /// Briefly true after a reset, to bounce the simulated island.
    @State private var pulse = false
    /// A picture the user picked to replace the bundled background.
    @State private var customBackground = UIImage(contentsOfFile: ContentView.customBackgroundFile.path)
    @State private var picking = false
    @State private var picked: PhotosPickerItem?

    private static let customBackgroundFile = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("picked-background.jpg")

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            homeScreen
            HiddenVolumeView(view: counter.volumeView).frame(width: 1, height: 1).opacity(0.01)
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 30).onEnded { g in
            let dy = g.translation.height
            guard abs(dy) > abs(g.translation.width) else { return }
            counter.step(dy < 0 ? 1 : -1)
        })
        .photosPicker(isPresented: $picking, selection: $picked, matching: .images)
        .onChange(of: picked) { item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return }
                try? image.jpegData(compressionQuality: 0.97)?.write(to: Self.customBackgroundFile)
                customBackground = image
            }
        }
        // The simulated island covers part of the status bar, so the app hides
        // it and draws the clock itself.
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .bottom)
        .onAppear {
            // Pictures stored by earlier versions under other names: drop them
            // so they cannot come back as the background.
            for name in ["background.jpg", "custom-background.jpg"] {
                try? FileManager.default.removeItem(at: Self.customBackgroundFile.deletingLastPathComponent().appendingPathComponent(name))
            }
            counter.start()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onChange(of: phase) { p in
            if p == .active { UIApplication.shared.isIdleTimerDisabled = true }
        }
    }

    // MARK: Home screen picture

    /// The only screen of the app: a home-screen picture with a simulated
    /// island for the counter and a few of its icons acting as controls.
    private var homeScreen: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                (customBackground.map(Image.init(uiImage:)) ?? Image("Background"))
                    .resizable().interpolation(.high).scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
                StatusBarClock()
                    .position(x: geo.size.width * 0.185, y: 30)
                SimulatedIsland(count: counter.count, seconds: counter.seconds)
                    .scaleEffect(pulse ? 1.25 : 1, anchor: .top)
                    .frame(width: geo.size.width, alignment: .center)
                    .padding(.top, 11)
                lcdIcons(in: geo.size)
                // Dock icons of the picture are the controls. Each keeps its
                // own artwork; only the reset one gets a small corner badge. The
                // second and fourth icons of the dock do nothing.
                // Phone, without a badge: leaves for the real Phone app. The
                // counter keeps running behind, in the real island.
                dockControl(nil, column: 0, in: geo.size) { openPhone() }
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
                // Photos, on the first row and without a badge: pick another
                // background picture. A long press goes back to the bundled one.
                iconButton(at: Self.photosIcon, in: geo.size, onLongPress: {
                    try? FileManager.default.removeItem(at: Self.customBackgroundFile)
                    customBackground = nil
                }) { picking = true }
            }
        }
        .ignoresSafeArea()
    }

    private static let blue = Color(red: 0.10, green: 0.50, blue: 0.95)

    // Geometry of the bundled picture, as fractions of its width and height.
    private static let pictureRatio: CGFloat = 1320.0 / 2868.0
    /// First three slots of the bottom row of icons, which the picture leaves empty.
    private static let lastRowX: [CGFloat] = [0.1564, 0.3855, 0.6135]
    private static let lastRowY: CGFloat = 0.702
    private static let lastRowLabelY: CGFloat = 0.754
    private static let dockIconX: [CGFloat] = [0.1716, 0.3898, 0.6091, 0.8274]
    private static let dockIconY: CGFloat = 0.9205
    private static let photosIcon = CGPoint(x: 0.3855, y: 0.134)
    private static let dockIconSide: CGFloat = 0.154      // of the width
    private static let badgeOffsetX: CGFloat = 0.0673     // of the width, from the icon centre
    private static let badgeY: CGFloat = 0.8875
    private static let badgeSide: CGFloat = 0.072         // of the width

    private static let lcd = Color(red: 0.74, green: 0.76, blue: 0.70)
    private static let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private static let darkGreen = Color(red: 0.05, green: 0.27, blue: 0.10)
    private static let darkRed = Color(red: 0.42, green: 0.08, blue: 0.08)
    private static let lcdRed = Color(red: 0.85, green: 0.15, blue: 0.15)
    private static let lcdGreen = Color(red: 0.05, green: 0.50, blue: 0.15)

    /// Three home-screen sized icons in the empty bottom row of the picture, with
    /// the fixed readings of the watch LCD: one clock per alarm and the MIN
    /// and MAX temperatures. They are decoration only and do nothing.
    private func lcdIcons(in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        let y = top + pictureHeight * Self.lastRowY
        return ZStack {
            lcdIcon(side) { AlarmClockFace(fromHour: 2, toHour: 6, color: Self.lcdGreen, textColor: Self.darkGreen, side: side) }
                .position(x: left + scale * Self.lastRowX[0], y: y)
            lcdIcon(side) { AlarmClockFace(fromHour: 10, toHour: 1, color: Self.lcdRed, textColor: Self.darkRed, upsideDownBell: true, side: side) }
                .position(x: left + scale * Self.lastRowX[1], y: y)
            appName("Wake up", scale, x: left + scale * Self.lastRowX[0], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Sleep", scale, x: left + scale * Self.lastRowX[1], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Temp", scale, x: left + scale * Self.lastRowX[2], y: top + pictureHeight * Self.lastRowLabelY)
            lcdIcon(side) {
                VStack(spacing: side * 0.06) {
                    temperatureLine("MIN", "-25°", Self.lcdRed, side)
                    temperatureLine("MAX", "+37°", Self.lcdGreen, side)
                }
            }
            .position(x: left + scale * Self.lastRowX[2], y: y)
        }
        .allowsHitTesting(false)
    }

    /// A name under an icon, in the style of the home-screen labels of the picture.
    private func appName(_ text: String, _ scale: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Text(text)
            .font(.system(size: scale * 0.0315, weight: .regular))
            .foregroundColor(.white)
            .shadow(color: .black.opacity(0.35), radius: 2)
            .fixedSize()
            .position(x: x, y: y)
    }

    private func lcdIcon<Content: View>(_ side: CGFloat, @ViewBuilder content: () -> Content) -> some View {
        RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
            .fill(Self.lcd)
            .frame(width: side, height: side)
            .overlay(content())
    }

    private func temperatureLine(_ label: String, _ value: String, _ color: Color, _ side: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: side * 0.05) {
            Text(label).font(.system(size: side * 0.13, weight: .heavy)).foregroundColor(Self.ink)
            Text(value).font(.system(size: side * 0.24, weight: .heavy, design: .monospaced)).foregroundColor(color)
        }
        .lineLimit(1).fixedSize()
    }

    /// Leaves for the real Phone app. iOS has no public way to open it without
    /// dialling, so this tries what a side-loaded app can: the Phone URL
    /// scheme, then the system workspace, and as a last resort it just sends
    /// this app to the background, which lands on the real home screen.
    private func openPhone() {
        Log.write("phone: tap")
        let app = UIApplication.shared
        let fallBack = {
            let workspace = (NSClassFromString("LSApplicationWorkspace") as? NSObject.Type)?
                .perform(NSSelectorFromString("defaultWorkspace"))?.takeUnretainedValue() as? NSObject
            let open = NSSelectorFromString("openApplicationWithBundleID:")
            if let workspace, workspace.responds(to: open) {
                Log.write("phone: workspace")
                _ = workspace.perform(open, with: "com.apple.mobilephone")
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                guard app.applicationState == .active else { return }
                Log.write("phone: suspend")
                app.perform(NSSelectorFromString("suspend"))
            }
        }
        guard let url = URL(string: "mobilephone://") else { return fallBack() }
        app.open(url, options: [:]) { ok in
            Log.write("phone: url \(ok)")
            if !ok { fallBack() }
        }
    }

    /// An invisible button over any icon of the picture.
    private func iconButton(at point: CGPoint, in size: CGSize, onLongPress: @escaping () -> Void = {},
                            action: @escaping () -> Void) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        return Color.clear
            .frame(width: side * 1.25, height: side * 1.35)
            .contentShape(Rectangle())
            .onTapGesture(perform: action)
            .onLongPressGesture(minimumDuration: 1, perform: onLongPress)
            .position(x: left + scale * point.x, y: top + pictureHeight * point.y)
    }

    /// A tappable dock icon of the picture, optionally with a notification-style
    /// badge on its top-right corner, where iOS draws the unread count.
    private func dockControl(_ symbol: String?, glyph: Color = .clear, fill: Color = .clear, column: Int, in size: CGSize,
                             onLongPress: @escaping () -> Void = {}, action: @escaping () -> Void) -> some View {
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
                .onLongPressGesture(minimumDuration: 1, perform: onLongPress)
                .position(x: iconX, y: iconY)
            if let symbol {
                Circle().fill(fill)
                    .frame(width: badge, height: badge)
                    .shadow(color: .black.opacity(0.25), radius: 1.5, y: 1)
                    .overlay(Image(systemName: symbol).font(.system(size: badge * 0.56, weight: .bold)).foregroundColor(glyph))
                    .position(x: iconX + scale * Self.badgeOffsetX, y: top + pictureHeight * Self.badgeY)
                    .allowsHitTesting(false)
            }
        }
    }
}

/// The phone's real time, drawn where the status bar shows it. The status bar
/// itself is hidden, because its right side would sit under the simulated island.
struct StatusBarClock: View {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        // Follow the 12 or 24 hour setting, without the am/pm suffix.
        let uses12 = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current)?.contains("a") ?? false
        f.dateFormat = uses12 ? "h:mm" : "H:mm"
        return f
    }()

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            Text(Self.formatter.string(from: context.date))
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
                .fixedSize()
        }
    }
}

/// A black pill drawn over the real Dynamic Island cutout: a stopwatch glyph
/// and the counter, together on the right of the camera so the clock on the
/// left of the status bar stays free.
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
            // Invisible counterweight so the cutout stays centred on screen
            // although the pill only grows to the right.
            content.hidden()
            HStack(spacing: 0) {
                Color.clear.frame(width: cutout.width - 20, height: cutout.height)
                content
            }
            .padding(.horizontal, 12)
            .background(Capsule().fill(Color.black))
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
