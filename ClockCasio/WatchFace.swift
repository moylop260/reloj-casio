import SwiftUI

/// Rectangle with cut corners, like the resin case of an F-91W.
struct CutCornerShape: Shape {
    var cut: CGFloat
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX + cut, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - cut, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + cut))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - cut))
        p.addLine(to: CGPoint(x: r.maxX - cut, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + cut, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - cut))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + cut))
        p.closeSubpath()
        return p
    }
}

/// A retro digital watch (strap, resin case, printed dial) around the LCD.
struct WatchFace: View {
    let count: Int
    let seconds: Int
    /// Full width available; every measure derives from it.
    let width: CGFloat
    /// Actions of the HIDE, WR and RESET labels of the dial.
    var onHide: () -> Void = {}
    var onPower: () -> Void = {}
    var onReset: () -> Void = {}

    private var u: CGFloat { width / 100 }
    private let lcd = Color(red: 0.74, green: 0.76, blue: 0.70)
    private let ink = Color(red: 0.10, green: 0.12, blue: 0.10)
    private let resin = Color(red: 0.13, green: 0.13, blue: 0.14)
    private let strapColor = Color(red: 0.10, green: 0.10, blue: 0.11)
    private let blue = Color(red: 0.18, green: 0.36, blue: 0.75)
    private let gold = Color(red: 0.93, green: 0.74, blue: 0.20)
    private let red = Color(red: 0.85, green: 0.15, blue: 0.15)
    private let darkGreen = Color(red: 0.05, green: 0.27, blue: 0.10)
    private let darkRed = Color(red: 0.42, green: 0.08, blue: 0.08)
    private let green = Color(red: 0.05, green: 0.50, blue: 0.15)

    var body: some View {
        ZStack {
            strap
            sideButtons
            caseBody
        }
        .frame(width: width, height: u * 170)
    }

    // MARK: Strap and case

    private var strap: some View {
        VStack(spacing: u * 9.8) {
            ForEach(0..<16, id: \.self) { _ in
                Capsule().fill(Color.black.opacity(0.55)).frame(width: u * 34, height: u * 0.8)
            }
        }
        .frame(width: u * 62, height: u * 170)
        .background(strapColor)
        .cornerRadius(u * 3)
    }

    private var sideButtons: some View {
        HStack {
            VStack(spacing: u * 22) { pusher; pusher }
            Spacer()
            pusher.offset(y: u * 14)
        }
        .frame(width: u * 99)
    }

    private var pusher: some View {
        RoundedRectangle(cornerRadius: u)
            .fill(LinearGradient(colors: [.white, .gray, .white], startPoint: .top, endPoint: .bottom))
            .frame(width: u * 4, height: u * 6)
    }

    private var caseBody: some View {
        dial
            .padding(u * 6)
            .background(CutCornerShape(cut: u * 9).fill(resin))
            .overlay(CutCornerShape(cut: u * 9).stroke(Color.white.opacity(0.10), lineWidth: u * 0.5))
            .frame(width: u * 94)
    }

    // MARK: Printed dial

    private var dial: some View {
        VStack(spacing: u * 1.8) {
            HStack(alignment: .firstTextBaseline) {
                Text("CASIO").font(.system(size: u * 6.2, weight: .heavy)).foregroundColor(.white)
                Spacer()
                Text("F-91W").font(.system(size: u * 4.6, weight: .heavy)).italic().foregroundColor(gold)
            }
            .padding(.horizontal, u * 6)
            blueLine
            HStack(spacing: u * 1.5) {
                arrow(left: true)
                print("LIGHT", .white)
                Spacer()
                print("ALARM CHRONOGRAPH", gold, size: 3.2)
            }
            .padding(.horizontal, u * 2)
            VStack(alignment: .leading, spacing: u * 1.5) {
                HStack(alignment: .bottom, spacing: u * 2) {
                    HStack(spacing: u * 1.5) {
                        alarm("2:06am", darkGreen)
                        alarm("10:01pm", darkRed, upsideDown: true)
                    }
                    Spacer()
                    temperature("MIN", "-25°", red)
                    temperature("MAX", "+37°", green)
                }
                .font(.system(size: u * 4.4, weight: .heavy, design: .monospaced))
                LCDTime(count: count, seconds: seconds, unit: u * 0.92)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, u * 3.5)
            .padding(.vertical, u * 3)
            .frame(maxWidth: .infinity)
            .background(lcd)
            .cornerRadius(u * 2)
            HStack(spacing: u * 1.5) {
                arrow(left: true)
                print("MODE", .white)
                Spacer()
                print("ALARM ON·OFF/24HR", .white)
                arrow(left: false)
            }
            .padding(.horizontal, u * 2)
            blueLine
            // The printed bottom row doubles as the controls of the app.
            HStack {
                Text("HIDE").foregroundColor(green)
                    .padding(.vertical, u * 2).contentShape(Rectangle())
                    .onTapGesture { onHide() }
                Spacer()
                HStack(spacing: u) {
                    Image(systemName: "power").font(.system(size: u * 3.4, weight: .heavy))
                    Text("WR").italic()
                }
                .foregroundColor(red)
                .padding(.horizontal, u * 3).padding(.vertical, u * 0.6)
                .overlay(RoundedRectangle(cornerRadius: u * 2).stroke(blue, lineWidth: u * 0.6))
                .padding(.vertical, u * 1.4).contentShape(Rectangle())
                .onTapGesture { onPower() }
                Spacer()
                Text("RESET").foregroundColor(.white)
                    .padding(.vertical, u * 2).contentShape(Rectangle())
                    .onTapGesture { onReset() }
            }
            .font(.system(size: u * 4.2, weight: .heavy))
            .padding(.horizontal, u * 3)
            .padding(.vertical, -u * 1.4)
        }
        .padding(u * 3.5)
        .background(Color.black)
        .cornerRadius(u * 7)
        .overlay(RoundedRectangle(cornerRadius: u * 7).inset(by: u * 1.2).stroke(blue, lineWidth: u * 0.9))
    }

    private func temperature(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: -u * 0.6) {
            Text(label).font(.system(size: u * 2.2, weight: .heavy)).foregroundColor(ink)
            Text(value).foregroundColor(color)
        }
        .fixedSize()
    }

    private func alarm(_ text: String, _ color: Color, upsideDown: Bool = false) -> some View {
        HStack(spacing: u * 0.6) {
            Image(systemName: "bell.fill").font(.system(size: u * 2.4)).foregroundColor(ink)
                .scaleEffect(y: upsideDown ? -1 : 1)
            Text(text).font(.system(size: u * 3.4, weight: .heavy, design: .monospaced)).foregroundColor(color)
        }
        .lineLimit(1).fixedSize()
    }

    private var blueLine: some View {
        Rectangle().fill(blue).frame(height: u * 0.7).padding(.horizontal, u * 2.5)
    }

    private func print(_ s: String, _ color: Color, size: CGFloat = 2.8) -> some View {
        Text(s).font(.system(size: u * size, weight: .bold)).foregroundColor(color).lineLimit(1).fixedSize()
    }

    private func arrow(left: Bool) -> some View {
        Image(systemName: left ? "arrowtriangle.left.fill" : "arrowtriangle.right.fill")
            .font(.system(size: u * 2.2)).foregroundColor(red)
    }
}
