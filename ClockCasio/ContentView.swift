import PhotosUI
import SwiftUI

struct ContentView: View {
    @StateObject private var counter = Counter()
    @Environment(\.scenePhase) private var phase
    /// A picture the user picked to replace the bundled background.
    @State private var customBackground = UIImage(contentsOfFile: ContentView.customBackgroundFile.path)
    @State private var picking = false
    @State private var picked: PhotosPickerItem?
    @State private var showingAlarms = false
    @State private var showingWeather = false
    @State private var showingSurvey = false

    private static let customBackgroundFile = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("picked-background.jpg")

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            homeScreen
            if showingAlarms { AlarmsScreen { showingAlarms = false } }
            if showingWeather {
                WeatherScreen(offset: counter.offset, factor: counter.factor, divisor: counter.divisor) { showingWeather = false }
            }
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 16).onEnded { g in
            // Swipes keep counting over the weather, so its numbers can be
            // watched as they change, but not over the alarms.
            guard !showingAlarms else { return }
            let dy = g.translation.height
            // A swipe down adds and a swipe up subtracts. A sideways swipe
            // leaves the count alone and only spends budget.
            counter.step(abs(dy) > abs(g.translation.width) ? (dy > 0 ? 1 : -1) : 0)
        })
        .photosPicker(isPresented: $picking, selection: $picked, matching: .images)
        .onChange(of: picked) { item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return }
                try? image.jpegData(compressionQuality: 0.97)?.write(to: Self.customBackgroundFile)
                customBackground = image
            }
        }
        .fullScreenCover(isPresented: $showingSurvey) {
            SurveyChat(onAnswer: counter.setDivisor) { showingSurvey = false }
        }
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .bottom)
        .onAppear {
            // Pictures stored by earlier versions under other names: drop them
            // so they cannot come back as the background.
            for name in ["background.jpg", "custom-background.jpg"] {
                try? FileManager.default.removeItem(at: Self.customBackgroundFile.deletingLastPathComponent().appendingPathComponent(name))
            }
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onChange(of: phase) { p in
            if p == .active { UIApplication.shared.isIdleTimerDisabled = true }
        }
    }

    // MARK: Home screen picture

    /// The only screen of the app: a home-screen picture with a few icons of
    /// its own, one of which shows the counter, and the dock icons as controls.
    private var homeScreen: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                (customBackground.map(Image.init(uiImage:)) ?? Image("Background"))
                    .resizable().interpolation(.high).scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
                lcdIcons(in: geo.size)
                iconButton(slot: 0, in: geo.size) { showingAlarms = true }
                iconButton(slot: 1, in: geo.size) { showingWeather = true }
                // The second dock icon resets everything, and a badge that
                // always reads zero tells it apart.
                dockControl(column: 1, in: geo.size, marked: false) {
                    counter.reset()
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
                badge("0", x: Self.dockIconX[1], y: Self.dockIconY, in: geo.size)
                badge("\(counter.divisor)", x: Self.dockIconX[2], y: Self.dockIconY, in: geo.size)
                // The third dock icon, whose badge is the divisor, changes it
                // through a survey by text message.
                dockControl(column: 2, in: geo.size, marked: false) { showingSurvey = true }
                dockControl(column: 0, in: geo.size) { openPhone() }
                dockControl(column: 3, in: geo.size, onLongPress: {
                    try? FileManager.default.removeItem(at: Self.customBackgroundFile)
                    customBackground = nil
                }) { picking = true }
            }
        }
        .ignoresSafeArea()
    }


    // Geometry of the bundled picture, as fractions of its width and height.
    private static let pictureRatio: CGFloat = 1320.0 / 2868.0
    /// First three slots of the bottom row of icons, which the picture leaves empty.
    private static let lastRowX: [CGFloat] = [0.1564, 0.3855, 0.6135]
    private static let lastRowY: CGFloat = 0.702
    private static let lastRowLabelY: CGFloat = 0.754
    private static let dockIconX: [CGFloat] = [0.1716, 0.3898, 0.6091, 0.8274]
    private static let dockIconY: CGFloat = 0.9205
    private static let dockIconSide: CGFloat = 0.154      // of the width

    /// Home-screen sized icons in the empty bottom row of the picture: a
    /// clock that shows the counter on its seconds hand and opens a list of
    /// alarms, and a weather icon that tells the factor of the counter over
    /// its divisor without a number and opens a weather screen.
    private func lcdIcons(in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        let y = top + pictureHeight * Self.lastRowY
        return ZStack {
            TimelineView(.periodic(from: .now, by: 1)) { time in
                ClockIcon(date: time.date, offset: counter.offset, side: side)
            }
            .position(x: left + scale * Self.lastRowX[0], y: y)
            WeatherIcon(factor: counter.factor, side: side)
                .position(x: left + scale * Self.lastRowX[1], y: y)
            appName("Clima", scale, x: left + scale * Self.lastRowX[1], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Alarm", scale, x: left + scale * Self.lastRowX[0], y: top + pictureHeight * Self.lastRowLabelY)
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

    /// Leaves for the real Phone app. iOS has no public way to open it without
    /// dialling, so this tries what a side-loaded app can: the Phone URL
    /// scheme, then the system workspace, and as a last resort it just sends
    /// this app to the background, which lands on the real home screen.
    private func openPhone() {
        let app = UIApplication.shared
        let fallBack = {
            let workspace = (NSClassFromString("LSApplicationWorkspace") as? NSObject.Type)?
                .perform(NSSelectorFromString("defaultWorkspace"))?.takeUnretainedValue() as? NSObject
            let open = NSSelectorFromString("openApplicationWithBundleID:")
            if let workspace, workspace.responds(to: open) {
                _ = workspace.perform(open, with: "com.apple.mobilephone")
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                guard app.applicationState == .active else { return }
                app.perform(NSSelectorFromString("suspend"))
            }
        }
        guard let url = URL(string: "mobilephone://") else { return fallBack() }
        app.open(url, options: [:]) { ok in
            if !ok { fallBack() }
        }
    }

    /// An invisible button over one of the icons of the bottom row.
    private func iconButton(slot: Int, in size: CGSize, action: @escaping () -> Void) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        return Color.clear
            .frame(width: side * 1.25, height: side * 1.25)
            .contentShape(Rectangle())
            .onTapGesture(perform: action)
            .position(x: left + scale * Self.lastRowX[slot], y: top + pictureHeight * Self.lastRowY)
    }

    /// A red badge on the icon centred at `x`, `y` of the picture, like the
    /// ones of unread messages. Like the real badges it keeps its right edge
    /// and grows to the left.
    private func badge(_ text: String, x: CGFloat, y: CGFloat, in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let height = scale * 0.0606, minWidth = scale * 0.0735
        return Text(text)
            .font(.system(size: scale * 0.0405))
            .foregroundColor(.white)
            .fixedSize()
            .padding(.horizontal, scale * 0.0125)
            .frame(minWidth: minWidth, minHeight: height, maxHeight: height)
            .background(Capsule().fill(Color(red: 0.92, green: 0.30, blue: 0.26)))
            .frame(width: scale * 0.3, alignment: .trailing)
            .position(x: left + scale * (x + 0.1037 - 0.15), y: top + pictureHeight * (y - 0.0331))
            .allowsHitTesting(false)
    }

    /// A tappable dock icon of the picture, `marked` by a soft shadow hugging
    /// its edge to tell it apart from the icons that do nothing.
    private func dockControl(column: Int, in size: CGSize, marked: Bool = true, onLongPress: @escaping () -> Void = {},
                             action: @escaping () -> Void) -> some View {
        // The picture is scaled to fill and centred, like the Image above.
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        return RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
            .stroke(Color.black.opacity(marked ? 0.6 : 0), lineWidth: 3.5)
            .blur(radius: 2.5)
            .frame(width: side, height: side)
            .padding(side * 0.15)
            .contentShape(Rectangle())
            .onTapGesture(perform: action)
            .onLongPressGesture(minimumDuration: 1, perform: onLongPress)
            .position(x: left + scale * Self.dockIconX[column], y: top + pictureHeight * Self.dockIconY)
    }
}
