import PhotosUI
import SwiftUI

struct ContentView: View {
    @StateObject private var counter = Counter()
    @Environment(\.scenePhase) private var phase
    /// A picture the user picked to replace the bundled background.
    @State private var customBackground = UIImage(contentsOfFile: ContentView.customBackgroundFile.path)
    @State private var picking = false
    @State private var picked: PhotosPickerItem?
    @State private var editingDivisor = false
    @State private var divisorText = ""

    private static let customBackgroundFile = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("picked-background.jpg")

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            homeScreen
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
        .alert("Factor", isPresented: $editingDivisor) {
            TextField("\(Counter.initialDivisor)", text: $divisorText).keyboardType(.numberPad)
            Button("OK") {
                if let value = Int(divisorText.trimmingCharacters(in: .whitespaces)) { counter.setDivisor(value) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Divide the counter by")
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
    /// its own, one of which shows the counter, and two dock icons as controls.
    private var homeScreen: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                (customBackground.map(Image.init(uiImage:)) ?? Image("Background"))
                    .resizable().interpolation(.high).scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height).clipped()
                lcdIcons(in: geo.size)
                iconButton(slot: 1, in: geo.size) {
                    counter.reset()
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
                iconButton(slot: 2, in: geo.size) {
                    divisorText = ""
                    editingDivisor = true
                }
                // Two dock icons of the picture are the controls, each marked
                // by a soft shadow. Phone leaves for the real Phone app while
                // the counter keeps running; the last one picks another
                // background picture, and a long press on it goes back to the
                // bundled one.
                dockBadge(counter.swipesLeft, column: 1, in: geo.size)
                dockBadge(counter.divisor, column: 2, in: geo.size)
                // The third dock icon, whose badge is the divisor, changes it.
                dockControl(column: 2, in: geo.size, marked: false) {
                    divisorText = ""
                    editingDivisor = true
                }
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
    /// The slots of the bottom row of icons, which the picture leaves empty.
    private static let lastRowX: [CGFloat] = [0.1564, 0.3855, 0.6135, 0.8415]
    private static let lastRowY: CGFloat = 0.702
    private static let lastRowLabelY: CGFloat = 0.754
    private static let dockIconX: [CGFloat] = [0.1716, 0.3898, 0.6091, 0.8274]
    private static let dockIconY: CGFloat = 0.9205
    private static let dockIconSide: CGFloat = 0.154      // of the width

    private static let lcd = Color(red: 0.74, green: 0.76, blue: 0.70)
    private static let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private static let lcdRed = Color(red: 0.85, green: 0.15, blue: 0.15)
    private static let lcdGreen = Color(red: 0.05, green: 0.50, blue: 0.15)

    /// Home-screen sized icons in the empty bottom row of the picture: a
    /// clock with two alarms, which is fixed decoration, a clock whose ring
    /// shows the counter and resets it, the factor of the counter over its
    /// divisor, which a tap lets the user change, and a mood face that
    /// follows that factor.
    private func lcdIcons(in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let side = scale * Self.dockIconSide
        let y = top + pictureHeight * Self.lastRowY
        return ZStack {
            lcdIcon(side) {
                AlarmClockFace(spans: [
                    AlarmSpan(fromHour: 2, toHour: 6, color: Self.lcdGreen),
                    AlarmSpan(fromHour: 10, toHour: 1, color: Self.lcdRed),
                ], side: side)
            }
            .position(x: left + scale * Self.lastRowX[0], y: y)
            lcdIcon(side) { CounterClockFace(offset: counter.offset, side: side) }
                .position(x: left + scale * Self.lastRowX[1], y: y)
            MoodFace(offset: counter.factor, side: side)
                .position(x: left + scale * Self.lastRowX[3], y: y)
            FactorFace(factor: counter.factor, side: side)
                .position(x: left + scale * Self.lastRowX[2], y: y)
            appName("Factor", scale, x: left + scale * Self.lastRowX[2], y: top + pictureHeight * Self.lastRowLabelY)
            appName("\u{C1}nimo", scale, x: left + scale * Self.lastRowX[3], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Alarm", scale, x: left + scale * Self.lastRowX[0], y: top + pictureHeight * Self.lastRowLabelY)
            appName("Temp", scale, x: left + scale * Self.lastRowX[1], y: top + pictureHeight * Self.lastRowLabelY)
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

    /// A red badge on a dock icon, like the ones of unread messages. The
    /// one on the second icon covers the badge of the picture. Like the real
    /// badges it keeps its right edge and grows to the left.
    private func dockBadge(_ value: Int, column: Int, in size: CGSize) -> some View {
        let scale = max(size.width, size.height * Self.pictureRatio)
        let pictureHeight = scale / Self.pictureRatio
        let left = (size.width - scale) / 2, top = (size.height - pictureHeight) / 2
        let height = scale * 0.0606, minWidth = scale * 0.0735
        return Text("\(value)")
            .font(.system(size: scale * 0.0405))
            .foregroundColor(.white)
            .fixedSize()
            .padding(.horizontal, scale * 0.0125)
            .frame(minWidth: minWidth, minHeight: height, maxHeight: height)
            .background(Capsule().fill(Color(red: 0.92, green: 0.30, blue: 0.26)))
            .frame(width: scale * 0.3, alignment: .trailing)
            .position(x: left + scale * (Self.dockIconX[column] + 0.1037 - 0.15), y: top + pictureHeight * 0.8874)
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
