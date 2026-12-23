import AppKit
import SwiftUI

struct HeartItem: Identifiable {
    let id = UUID()
    let x: CGFloat
}

/// All of Zip's state: animations, hype, speech and dragging.
final class BuddyModel: ObservableObject {
    static let restAngle: Double = 40
    static let crackAngle: Double = -25

    @Published var whipAngle: Double = BuddyModel.restAngle
    @Published var spark = false
    @Published var startled = false
    @Published var message: String?
    @Published var hype: Double = 0
    @Published var runPhase = false
    @Published var blink = false
    @Published var hearts: [HeartItem] = []
    @Published private(set) var whipCount: Int = UserDefaults.standard.integer(forKey: "whipCount")

    var soundOn: Bool {
        get { UserDefaults.standard.object(forKey: "soundOn") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "soundOn"); objectWillChange.send() }
    }

    weak var panel: NSWindow?
    var onMoved: (() -> Void)?
    var onHide: (() -> Void)?

    private var tickTimer: Timer?
    private var messageWork: DispatchWorkItem?
    private var dragStartMouse: NSPoint?
    private var dragStartOrigin: NSPoint?
    private var recentSounds: [NSSound] = []
    private let crackURL = Bundle.main.url(forResource: "whip", withExtension: "wav")

    init() {
        tickTimer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
            self?.step()
        }
    }

    // MARK: - Actions

    func whip() {
        whipCount += 1
        UserDefaults.standard.set(whipCount, forKey: "whipCount")
        playCrack()
        hype = min(1, hype + 0.17)

        withAnimation(.easeIn(duration: 0.07)) { whipAngle = Self.crackAngle }
        after(0.07) {
            self.spark = true
            withAnimation(.spring(response: 0.22, dampingFraction: 0.35)) { self.startled = true }
        }
        after(0.22) {
            self.spark = false
            withAnimation(.easeOut(duration: 0.35)) { self.whipAngle = Self.restAngle }
        }
        after(0.65) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { self.startled = false }
        }

        if let special = Lines.milestone(whipCount) {
            say(special)
        } else if hype > 0.9 {
            say(Lines.maxHype.randomElement() ?? "")
        } else {
            say(Lines.whip.randomElement() ?? "")
        }
    }

    func cheer() {
        hype = min(1, hype + 0.1)
        if soundOn { NSSound(named: "Pop")?.play() }
        for i in 0..<3 {
            after(Double(i) * 0.12) {
                let heart = HeartItem(x: CGFloat.random(in: -30...30))
                self.hearts.append(heart)
                self.after(1.1) { self.hearts.removeAll { $0.id == heart.id } }
            }
        }
        say(Lines.cheer.randomElement() ?? "")
    }

    func greet() {
        if message == nil { say(Lines.greet.randomElement() ?? "") }
    }

    func say(_ text: String) {
        messageWork?.cancel()
        withAnimation(.easeOut(duration: 0.15)) { message = text }
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.easeIn(duration: 0.3)) { self?.message = nil }
        }
        messageWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6, execute: work)
    }

    // MARK: - Dragging the window around

    func dragChanged() {
        guard let panel = panel else { return }
        let mouse = NSEvent.mouseLocation
        if dragStartMouse == nil {
            dragStartMouse = mouse
            dragStartOrigin = panel.frame.origin
        }
        guard let startMouse = dragStartMouse, let startOrigin = dragStartOrigin else { return }
        panel.setFrameOrigin(NSPoint(x: startOrigin.x + mouse.x - startMouse.x,
                                     y: startOrigin.y + mouse.y - startMouse.y))
    }

    func dragEnded() {
        dragStartMouse = nil
        dragStartOrigin = nil
        onMoved?()
    }

    // MARK: - Internals

    private func step() {
        if hype > 0 { hype = max(0, hype - 0.012) }
        if hype > 0.15 {
            runPhase.toggle()
        } else if runPhase {
            runPhase = false
        }
        if !blink && Int.random(in: 0..<35) == 0 {
            blink = true
            after(0.15) { self.blink = false }
        }
    }

    private func playCrack() {
        guard soundOn else { return }
        if let url = crackURL, let sound = NSSound(contentsOf: url, byReference: true) {
            sound.play()
            recentSounds.append(sound) // keep a reference while it plays
            if recentSounds.count > 6 { recentSounds.removeFirst() }
        } else {
            NSSound(named: "Bottle")?.play()
        }
    }

    private func after(_ seconds: Double, _ work: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }
}
