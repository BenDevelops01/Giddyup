import AppKit
import SwiftUI

/// The floating window's content: speech bubble, Zip, the whip and the hype meter.
struct BuddyView: View {
    @ObservedObject var model: BuddyModel

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                if let text = model.message {
                    SpeechBubble(text: text)
                        .transition(.scale(scale: 0.6, anchor: .bottom).combined(with: .opacity))
                }
            }
            .frame(height: 52, alignment: .bottom)

            HStack(alignment: .bottom, spacing: -18) {
                ZStack {
                    SpeedLines(amount: model.hype).offset(x: -58, y: -6)
                    ZipView(startled: model.startled,
                            blink: model.blink,
                            running: model.hype > 0.15,
                            runPhase: model.runPhase)
                    ForEach(model.hearts) { heart in
                        FloatingHeart(x: heart.x)
                    }
                }
                .frame(width: 110, height: 100)

                WhipView(angle: model.whipAngle, spark: model.spark)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                // Option-click to cheer instead of whip.
                if NSEvent.modifierFlags.contains(.option) { model.cheer() } else { model.whip() }
            }
            .gesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { _ in model.dragChanged() }
                    .onEnded { _ in model.dragEnded() }
            )
            .contextMenu {
                Button("Crack the whip 🏇") { model.whip() }
                Button("Cheer Zip on 💖") { model.cheer() }
                Divider()
                Button("Hide until next time") { model.onHide?() }
            }

            HypeMeter(hype: model.hype, count: model.whipCount)
        }
        .frame(width: 240, height: 210)
    }
}

/// Zip: an original little orange sprinter with a blue sweatband.
struct ZipView: View {
    let startled: Bool
    let blink: Bool
    let running: Bool
    let runPhase: Bool

    private let skinTop = Color(red: 1.00, green: 0.66, blue: 0.36)
    private let skinBottom = Color(red: 0.91, green: 0.42, blue: 0.20)
    private let band = Color(red: 0.20, green: 0.55, blue: 0.95)

    var body: some View {
        ZStack {
            HStack(spacing: 22) {
                foot(up: running && runPhase)
                foot(up: running && !runPhase)
            }
            .offset(y: 40)

            ZStack {
                LinearGradient(colors: [skinTop, skinBottom], startPoint: .top, endPoint: .bottom)
                Rectangle().fill(band).frame(height: 9).offset(y: -22)
                face.offset(y: 6)
            }
            .frame(width: 84, height: 76)
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            .shadow(color: .black.opacity(0.25), radius: 3, y: 2)

            // Sweatband tails flapping behind
            Capsule().fill(band)
                .frame(width: 16, height: 6)
                .rotationEffect(.degrees(running ? (runPhase ? -25 : -5) : -15))
                .offset(x: -46, y: -20)
        }
        .scaleEffect(x: startled ? 1.14 : 1, y: startled ? 0.86 : 1, anchor: .bottom)
        .offset(x: running ? (runPhase ? -1.5 : 1.5) : 0, y: startled ? -6 : 0)
    }

    private func foot(up: Bool) -> some View {
        Capsule().fill(skinBottom)
            .frame(width: 18, height: 9)
            .offset(y: up ? -4 : 0)
    }

    private var face: some View {
        VStack(spacing: 6) {
            HStack(spacing: 16) { eye; eye }
            mouth
        }
    }

    private var eye: some View {
        ZStack {
            Ellipse().fill(Color.white)
                .frame(width: startled ? 17 : 13, height: blink ? 2 : (startled ? 19 : 15))
            if !blink {
                Circle().fill(Color.black)
                    .frame(width: startled ? 5 : 7, height: startled ? 5 : 7)
                    .offset(x: startled ? 0 : 1.5, y: 1)
            }
        }
    }

    @ViewBuilder private var mouth: some View {
        if startled {
            Ellipse().fill(Color(red: 0.25, green: 0.10, blue: 0.12)).frame(width: 10, height: 12)
        } else {
            Smile()
                .stroke(Color(red: 0.30, green: 0.12, blue: 0.06), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 18, height: 7)
        }
    }
}

struct Smile: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                          control: CGPoint(x: rect.midX, y: rect.maxY + 4))
        return path
    }
}

struct WhipView: View {
    let angle: Double
    let spark: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            WhipLash()
                .stroke(Color(red: 0.35, green: 0.22, blue: 0.13), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            Capsule()
                .fill(Color(red: 0.45, green: 0.28, blue: 0.15))
                .frame(width: 8, height: 30)
                .rotationEffect(.degrees(-30), anchor: .bottom)
                .offset(x: -4)
        }
        .frame(width: 80, height: 80)
        .overlay(alignment: .topLeading) {
            if spark {
                Text("💥").font(.system(size: 26)).offset(x: -12, y: -12)
            }
        }
        .rotationEffect(.degrees(angle), anchor: .bottomTrailing)
    }
}

struct WhipLash: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX - 16, y: rect.maxY - 28))
        path.addCurve(to: CGPoint(x: rect.minX + 4, y: rect.minY + 6),
                      control1: CGPoint(x: rect.maxX - 10, y: rect.minY + 8),
                      control2: CGPoint(x: rect.midX - 6, y: rect.minY - 4))
        return path
    }
}

struct SpeechBubble: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundColor(.black)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
            )
            .frame(maxWidth: 220)
    }
}

struct SpeedLines: View {
    let amount: Double

    var body: some View {
        VStack(alignment: .trailing, spacing: 9) {
            ForEach(0..<3, id: \.self) { i in
                Capsule().fill(Color.white.opacity(0.9))
                    .frame(width: i == 1 ? 26 : 16, height: 3)
            }
        }
        .shadow(color: .black.opacity(0.35), radius: 1)
        .opacity(min(1, amount * 1.6))
    }
}

struct FloatingHeart: View {
    let x: CGFloat
    @State private var rising = false

    var body: some View {
        Text("💖")
            .font(.system(size: 18))
            .offset(x: x, y: rising ? -70 : -10)
            .opacity(rising ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: 1.0)) { rising = true }
            }
    }
}

struct HypeMeter: View {
    let hype: Double
    let count: Int

    var body: some View {
        HStack(spacing: 6) {
            Text("HYPE")
                .font(.system(size: 9, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.25))
                Capsule()
                    .fill(LinearGradient(colors: [.green, .yellow, .orange, .red],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(0, 90 * hype))
            }
            .frame(width: 90, height: 7)
            Text("\(count)")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.85))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(Color.black.opacity(0.55)))
    }
}
