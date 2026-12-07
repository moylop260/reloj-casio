import ActivityKit
import AudioToolbox
import AVFoundation
import MediaPlayer
import SwiftUI

/// Volume up = +1, volume down = -1. Holding volume down for 5 s resets to 18:30.
/// The count is shown in the Dynamic Island through a Live Activity. A silent,
/// looping audio track keeps the app alive so it keeps seeing the buttons
/// while it is in the background.
final class VolumeCounter: ObservableObject {
    static let initialValue = 1830
    private let baseline: Float = 0.5
    private let holdSeconds: TimeInterval = 5

    private static let key = "count"
    @Published var count = UserDefaults.standard.object(forKey: VolumeCounter.key) as? Int ?? VolumeCounter.initialValue
    /// Runs 01...59 and wraps back to 01 without touching the count.
    @Published var seconds = 1
    /// Instant at which the seconds read "00"; re-based every 59 s so they wrap 59 -> 01.
    private var secondsBase = Date().addingTimeInterval(-1)
    private var secondsTimer: Timer?

    private let session = AVAudioSession.sharedInstance()
    private var observation: NSKeyValueObservation?
    private var lastVolume: Float = 0.5
    private var pendingState: CounterAttributes.ContentState?
    private var updating = false
    private var ticks = 0
    private var lastChange = Date.distantPast
    private let haptic = UIImpactFeedbackGenerator(style: .light)
    private var player: AVAudioPlayer?
    private var activity: Activity<CounterAttributes>?
    private var watchdog: Timer?
    private let repeatGap: TimeInterval = 0.2
    private let initialDelay: TimeInterval = 0.8
    private var lastEvent: Date?
    private var lastWasDown = false
    private var lastGap: TimeInterval = .infinity
    private var holdStart: Date?
    private var didReset = false
    let volumeView = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))

    func start() {
        guard observation == nil else { return }
        Log.clear(); Log.write("start")
        try? session.setCategory(.playback)
        try? session.setActive(true)
        startSilence()
        haptic.prepare()
        lastVolume = session.outputVolume
        observation = session.observe(\.outputVolume, options: [.new]) { [weak self] _, change in
            guard let self, let v = change.newValue else { return }
            DispatchQueue.main.async { self.handle(v) }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self.pin() }
        startActivity()
        let nc = NotificationCenter.default
        for n in [AVAudioSession.interruptionNotification, AVAudioSession.routeChangeNotification,
                  AVAudioSession.mediaServicesWereResetNotification, UIApplication.didBecomeActiveNotification,
                  UIApplication.didEnterBackgroundNotification] {
            nc.addObserver(forName: n, object: nil, queue: .main) { [weak self] note in
                Log.write("note \(note.name.rawValue) \(note.userInfo ?? [:])")
                self?.revive(force: true)
            }
        }
        nc.addObserver(forName: UIApplication.willTerminateNotification, object: nil, queue: .main) { [weak self] _ in
            self?.endActivitiesBlocking()
        }
        watchdog = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in self?.revive() }
        RunLoop.main.add(watchdog!, forMode: .common)
        secondsBase = Date().addingTimeInterval(-1)
        secondsTimer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self else { return }
            let v = self.session.outputVolume
            if abs(v - self.lastVolume) > 0.001 { Log.write("poll"); self.handle(v) }
            var e = Int(Date().timeIntervalSince(self.secondsBase))
            if e >= 60 {
                self.secondsBase = Date().addingTimeInterval(-1)
                e = 1
                self.updateActivity()
            }
            if e != self.seconds { self.seconds = e }
        }
        RunLoop.main.add(secondsTimer!, forMode: .common)
    }

    /// Re-arms the audio session and the silent loop if iOS stopped them.
    private func revive(force: Bool = false) {
        Log.write("tick playing=\(player?.isPlaying == true) vol=\(session.outputVolume) act=\(String(describing: activity?.activityState)) slider=\(volumeView.subviews.contains { $0 is UISlider })")
        try? session.setCategory(.playback)
        do { try session.setActive(true) } catch { Log.write("setActive error \(error)") }
        if player?.isPlaying != true { startSilence() }
        pin()
        // iOS silently drops updates when its budget runs out, so the island
        // can be left behind. Re-send the current state: right after a change,
        // on every app transition, and periodically otherwise.
        ticks += 1
        if force || Date().timeIntervalSince(lastChange) < 20 || ticks % 5 == 0 { updateActivity() }
        if showsLiveActivity, activity == nil || activity?.activityState != .active { startActivity() }
    }

    func reset() { set(Self.initialValue) }

    /// Light tap on every count change. The feedback generator is silent while
    /// the app is in the background, so there the system "peek" haptic is used.
    private func buzz() {
        if UIApplication.shared.applicationState == .active {
            haptic.impactOccurred(intensity: 0.4)
            haptic.prepare()
        } else {
            AudioServicesPlaySystemSound(1519)
        }
    }
    /// A touch gesture: same effect and feedback as one button press.
    func step(_ delta: Int) { set(count + delta); buzz() }
    func set(_ n: Int) {
        count = min(9999, max(0, n))
        lastChange = Date()
        UserDefaults.standard.set(count, forKey: Self.key)
        updateActivity()
    }

    private func handle(_ volume: Float) {
        let delta = volume - lastVolume
        Log.write("vol \(volume) delta=\(delta) count=\(count)")
        lastVolume = volume
        // One press moves the volume one step (about 0.06). A bigger jump is
        // our own re-centering, not a press.
        guard abs(delta) > 0.001, abs(delta) < 0.11 else { return }
        let now = Date()
        let up = delta > 0, down = !up
        defer { pin() }

        let gap = lastEvent.map { now.timeIntervalSince($0) } ?? .infinity
        let sameDirection = lastWasDown == down
        let previousGap = lastGap
        lastEvent = now; lastWasDown = down; lastGap = gap

        // A held button makes iOS repeat the event quickly. Those repeats are
        // not presses: they never change the count, they only time the hold.
        if sameDirection && gap < repeatGap {
            if holdStart == nil {
                // The press that started the hold may have been counted twice
                // (press + first repeat after the initial delay): undo one.
                if previousGap < initialDelay {
                    holdStart = now.addingTimeInterval(-gap - previousGap)
                    set(count + (down ? 1 : -1))
                } else {
                    holdStart = now.addingTimeInterval(-gap)
                }
            }
            if down, !didReset, now.timeIntervalSince(holdStart!) >= holdSeconds {
                didReset = true
                reset()
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            }
            return
        }

        // A real, separate press.
        holdStart = nil; didReset = false
        set(count + (up ? 1 : -1))
        buzz()
    }

    /// Re-centers the system volume once it drifts two or more steps, so
    /// there is always room to press in both directions.
    private func pin() {
        let v = session.outputVolume
        guard v <= 0.31 || v >= 0.69 else { return }
        guard let slider = volumeView.subviews.compactMap({ $0 as? UISlider }).first else { return }
        slider.value = baseline
    }

    /// Removes the Dynamic Island activity, stops the background audio and quits.
    func shutdown() {
        watchdog?.invalidate(); secondsTimer?.invalidate()
        observation = nil
        player?.stop()
        endActivitiesBlocking()
        try? session.setActive(false, options: [.notifyOthersOnDeactivation])
        exit(0)
    }

    /// Ends every activity and waits for it, so the island is gone before the process dies.
    func endActivitiesBlocking() {
        let done = DispatchSemaphore(value: 0)
        Task.detached {
            for a in Activity<CounterAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }
            done.signal()
        }
        _ = done.wait(timeout: .now() + 3)
    }

    // MARK: Live Activity (Dynamic Island)

    /// The counter is read on a clock icon of the picture now, so no Live
    /// Activity is started; flip this to bring the Dynamic Island back.
    private let showsLiveActivity = false

    private func startActivity() {
        guard showsLiveActivity else {
            for old in Activity<CounterAttributes>.activities { Task { await old.end(nil, dismissalPolicy: .immediate) } }
            return
        }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        for old in Activity<CounterAttributes>.activities { Task { await old.end(nil, dismissalPolicy: .immediate) } }
        activity = try? Activity.request(
            attributes: CounterAttributes(),
            content: .init(state: .init(count: count, secondsBase: secondsBase), staleDate: nil))
    }

    /// Sends the latest state, one update at a time and in order, so the
    /// island can never end up showing an older number than the app.
    private func updateActivity() {
        pendingState = CounterAttributes.ContentState(count: count, secondsBase: secondsBase)
        guard !updating else { return }
        updating = true
        Task { @MainActor in
            while let state = pendingState {
                pendingState = nil
                await activity?.update(.init(state: state, staleDate: nil))
            }
            updating = false
        }
    }

    // MARK: Silent audio to stay alive in background

    private func startSilence() {
        let rate = 8000, frames = rate // 1 s
        var wav = Data()
        func u32(_ v: Int) { var x = UInt32(v).littleEndian; wav.append(Data(bytes: &x, count: 4)) }
        func u16(_ v: Int) { var x = UInt16(v).littleEndian; wav.append(Data(bytes: &x, count: 2)) }
        wav.append("RIFF".data(using: .ascii)!); u32(36 + frames * 2)
        wav.append("WAVEfmt ".data(using: .ascii)!); u32(16); u16(1); u16(1)
        u32(rate); u32(rate * 2); u16(2); u16(16)
        wav.append("data".data(using: .ascii)!); u32(frames * 2)
        var samples = Data()
        for i in 0..<frames { var v = Int16(i % 2 == 0 ? 1 : -1).littleEndian; samples.append(Data(bytes: &v, count: 2)) }
        wav.append(samples)
        player?.stop()
        player = try? AVAudioPlayer(data: wav)
        player?.numberOfLoops = -1
        player?.volume = 1.0
        player?.play()
    }
}

/// Diagnostic log kept in the app's Documents folder.
enum Log {
    static let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("log.txt")
    static let fmt: DateFormatter = { let f = DateFormatter(); f.dateFormat = "HH:mm:ss.SSS"; return f }()
    static func clear() { try? Data().write(to: url) }
    static func write(_ msg: String) {
        let state = UIApplication.shared.applicationState.rawValue // 0 active, 1 inactive, 2 background
        let line = "\(fmt.string(from: Date())) s\(state) \(msg)\n"
        if let h = try? FileHandle(forWritingTo: url) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); try? h.close() }
        else { try? line.data(using: .utf8)!.write(to: url) }
    }
}

struct HiddenVolumeView: UIViewRepresentable {
    let view: MPVolumeView
    func makeUIView(context: Context) -> MPVolumeView { view }
    func updateUIView(_ uiView: MPVolumeView, context: Context) {}
}
