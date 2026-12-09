import SwiftUI

/// A weather icon that tells the factor of the counter without a number.
/// At zero it is a plain yellow sun. Above zero the sun grows five rays for
/// each point and turns from yellow to orange to red. Below zero it is a
/// moon at night, with one large crater for each point.
struct WeatherIcon: View {
    /// The factor of the counter, positive or negative.
    let factor: Int
    let side: CGFloat
    /// Whether to draw the square of a home-screen icon behind it.
    var tile = true

    static let maxRayPoints = 6
    /// Centre and radius of each crater, as fractions of the radius of the moon.
    static let craters: [(x: CGFloat, y: CGFloat, r: CGFloat)] = [
        (-0.30, -0.28, 0.24), (0.34, -0.12, 0.20), (-0.08, 0.36, 0.22), (0.36, 0.40, 0.16),
        (-0.46, 0.20, 0.15), (0.06, -0.50, 0.14), (0.02, -0.02, 0.13),
    ]
    private static let stars: [(x: CGFloat, y: CGFloat)] = [(0.14, 0.16), (0.86, 0.2), (0.8, 0.84), (0.16, 0.8), (0.5, 0.08)]

    /// Yellow at zero, orange halfway and red from five points on.
    private var sunColor: Color {
        let t = Double(min(max(factor, 0), 5)) / 5
        let mix: (Double, Double, Double) = t <= 0.5
            ? (1, 0.8 - 0.25 * t * 2, 0)
            : (1 - 0.09 * (t * 2 - 1), 0.55 - 0.39 * (t * 2 - 1), 0.12 * (t * 2 - 1))
        return Color(red: mix.0, green: mix.1, blue: mix.2)
    }

    var body: some View {
        Canvas { context, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            func disc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
            }
            if factor < 0 {
                let r = side * 0.33
                for star in Self.stars {
                    context.fill(disc(side * star.x, side * star.y, side * 0.017), with: .color(Color(red: 0.9, green: 0.92, blue: 1)))
                }
                context.fill(disc(c.x, c.y, r), with: .color(Color(red: 0.89, green: 0.89, blue: 0.92)))
                for crater in Self.craters.prefix(-factor) {
                    let x = c.x + crater.x * r, y = c.y + crater.y * r, q = crater.r * r
                    context.fill(disc(x, y, q), with: .color(Color(red: 0.63, green: 0.64, blue: 0.69)))
                    context.fill(disc(x + q * 0.07, y + q * 0.15, q * 0.78), with: .color(Color(red: 0.73, green: 0.75, blue: 0.78)))
                }
            } else {
                let r = side * 0.2
                let rays = min(factor, Self.maxRayPoints) * 5
                let few = rays <= 12
                var path = Path()
                for i in 0..<rays {
                    let a = 2 * CGFloat.pi * CGFloat(i) / CGFloat(rays) - .pi / 2
                    let from = r * 1.25, to = r * (few ? 1.95 : 1.8)
                    path.move(to: CGPoint(x: c.x + from * cos(a), y: c.y + from * sin(a)))
                    path.addLine(to: CGPoint(x: c.x + to * cos(a), y: c.y + to * sin(a)))
                }
                context.stroke(path, with: .color(sunColor), lineWidth: side * (few ? 0.035 : 0.022))
                context.fill(disc(c.x, c.y, r), with: .color(sunColor))
            }
        }
        .frame(width: side, height: side)
        // On the icon the factor is also written small, as a temperature.
        .overlay(alignment: .topLeading) {
            if tile {
                Text("\(factor)°")
                    .font(.system(size: side * 0.2, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.leading, side * 0.09).padding(.top, side * 0.05)
            }
        }
        .background {
            if tile {
                LinearGradient(
                    colors: factor < 0
                        ? [Color(red: 0.04, green: 0.07, blue: 0.19), Color(red: 0.14, green: 0.2, blue: 0.41)]
                        : [Color(red: 0.23, green: 0.58, blue: 0.94), Color(red: 0.47, green: 0.77, blue: 0.98)],
                    startPoint: .top, endPoint: .bottom)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: side * 0.235, style: .continuous))
    }
}
