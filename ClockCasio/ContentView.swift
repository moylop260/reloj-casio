import PhotosUI
import SwiftUI

struct ContentView: View {
    @StateObject private var counter = VolumeCounter()
    @Environment(\.scenePhase) private var phase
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

    /// The only screen of the app: a home-screen picture with a few icons of
    /// its own, one of which shows the counter, and two dock icons as controls.
    private var homeScreen: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                (customBackground.map(Image.init(uiImage:)) ?? Image("Background"))
                    .resizable().interpolation(.high).scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
                lcdIcons(in: geo.size)
                resetButton(in: geo.size)
                // Two dock icons of the picture are the controls, each marked
                // by a soft shadow. Phone leaves for the real Phone app while
                // the counter keeps running; the last one picks another
                // background picture, and a long press on it goes back to the
                // bundled one.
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
    /// The four slots of the bottom row of icons, which the picture leaves empty.
    private static let lastRowX: [CGFloat] = [0.1564, 0.3855, 0.6135, 0.8426]
    private static let lastRowY: CGFloat = 0.702
    private static let lastRowLabelY: CGFloat = 0.754
    private static let dockIconX: [CGFloat] = [0.1716, 0.3898, 0.6091, 0.8274]
    private static let dockIconY: CGFloat = 0.9205
    private static let dockIconSide: CGFloat = 0.154      // of the width

    private static let lcd = Color(red: 0.74, green: 0.76, blue: 0.70)
    private static let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private static let darkGreen = Color(red: 0.05, green: 0.27, blue: 0.10)
    private static let darkRed = Color(red: 0.42, green: 0.08, blue: 0.08)
    private static let lcdRed = Color(red: 0.85, green: 0.15, blue: 0.15)
    private static let lcdGreen = Color(red: 0.05, green: 0.50, blue: 0.15)

    /// Four home-screen sized icons in the empty bottom row of the picture:
    /// one clock per alarm and the MIN and MAX temperatures, which are fixed
    /// decoration, and a clock whose ring shows the counter and resets it.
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
            lcdIcon(side) { CounterClockFace(offset: counter.count - VolumeCounter.initialValue, side: side) }
                .position(x: left + scale * Self.lastRowX[3], y: y)
            appName("Wake up", scale, x: left + scale * Self.lastRowX[0], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Sleep", scale, x: left + scale * Self.lastRowX[1], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Temp", scale, x: left + scale * Self.lastRowX[2], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Temp", scale, x: left + scale * Self.lastRowX[3], y: top + pictureHeight * Self.lastRowLabelY)
            lcdIcon(side) {
                VStack(spacing: side * 0.06) {
                    temperatureLine("MIN", "-5°", Self.lcdRed, side)
                    temperatureLine("MAX", "+7°", Self.lcdGreen, side)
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

    /// An invisible button over the counter clock icon: a tap resets the
    /// counter, with a success haptic to confirm it.
    private func resetButton(in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        return Color.clear
            .frame(width: side * 1.25, height: side * 1.25)
            .contentShape(Rectangle())
            .onTapGesture {
                counter.reset()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
            .position(x: left + scale * Self.lastRowX[3], y: top + pictureHeight * Self.lastRowY)
    }

    /// A tappable dock icon of the picture, with a soft shadow hugging its
    /// edge to tell it apart from the icons that do nothing.
    private func dockControl(column: Int, in size: CGSize, onLongPress: @escaping () -> Void = {},
                             action: @escaping () -> Void) -> some View {
        // The picture is scaled to fill and centred, like the Image above.
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        return RoundedRectangle(cornerRadius: side * 0.235, style: .continuous)
            .stroke(Color.black.opacity(0.6), lineWidth: 3.5)
            .blur(radius: 2.5)
            .frame(width: side, height: side)
            .padding(side * 0.15)
            .contentShape(Rectangle())
            .onTapGesture(perform: action)
            .onLongPressGesture(minimumDuration: 1, perform: onLongPress)
            .position(x: left + scale * Self.dockIconX[column], y: top + pictureHeight * Self.dockIconY)
    }
}
