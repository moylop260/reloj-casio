import PhotosUI
import SwiftUI

struct ContentView: View {
    private static let backgroundFile = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("background.jpg")

    @StateObject private var counter = VolumeCounter()
    @Environment(\.scenePhase) private var phase
    /// Hidden mode: only a background picture and a simulated island.
    @State private var hidden = false
    @State private var background = UIImage(contentsOfFile: ContentView.backgroundFile.path)
    @State private var picking = false
    @State private var picked: PhotosPickerItem?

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
        .photosPicker(isPresented: $picking, selection: $picked, matching: .images)
        .onChange(of: picked) { item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self), let image = UIImage(data: data) else { return }
                try? image.jpegData(compressionQuality: 0.95)?.write(to: Self.backgroundFile)
                background = image
                hidden = true
            }
        }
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
                    // Tap hides the watch; a long press picks another background.
                    icon("eye.slash", .white)
                        .onTapGesture { if background == nil { picking = true } else { hidden = true } }
                        .onLongPressGesture(minimumDuration: 0.8) { picking = true }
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
                if let background {
                    Image(uiImage: background).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height).clipped()
                }
                SimulatedIsland(count: counter.count, seconds: counter.seconds)
                    .frame(width: geo.size.width, alignment: .center)
                    .padding(.top, 11)
            }
        }
        .ignoresSafeArea()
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
/// left of the camera and the counter right of it, like the system stopwatch.
struct SimulatedIsland: View {
    let count: Int
    let seconds: Int

    /// Size of the hardware cutout, in points.
    private let cutout = CGSize(width: 126, height: 37)
    private var minutes: Int { count % 100 }
    private var minuteColor: Color {
        if minutes >= 37 { return Color(red: 0.25, green: 0.85, blue: 0.35) }
        if minutes <= 25 { return Color(red: 1.0, green: 0.30, blue: 0.28) }
        return Color(red: 0.95, green: 0.80, blue: 0.20)
    }

    private let iconWidth: CGFloat = 22

    var body: some View {
        HStack(spacing: 0) {
            // Invisible counterweight so the cutout stays centred on screen
            // although the pill is wider on the right than on the left.
            label.hidden().padding(.trailing, -iconWidth)
            HStack(spacing: 0) {
                Image(systemName: "stopwatch.fill").font(.system(size: 15)).foregroundColor(.orange)
                    .frame(width: iconWidth)
                Color.clear.frame(width: cutout.width - 20, height: cutout.height)
                label
            }
            .padding(.horizontal, 12)
            .background(Capsule().fill(Color.black))
        }
    }

    private var label: some View {
        HStack(spacing: 0) {
            Text(String(format: "%02d", count / 100))
            Text(":")
            Text(String(format: "%02d", minutes)).foregroundColor(minuteColor)
            Text(":")
            Text(String(format: "%02d", seconds))
            Text(" hrs").font(.system(size: 9, weight: .bold)).foregroundColor(.white.opacity(0.8))
        }
        .font(.system(size: 13, weight: .bold).monospacedDigit())
        .foregroundColor(.white)
        .lineLimit(1)
        .fixedSize()
    }
}
