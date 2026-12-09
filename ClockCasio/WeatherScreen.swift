import SwiftUI

/// A skin of the Weather app that tells the counter as a temperature in
/// degrees Celsius: warm above the start, cold below it. The factor is the
/// "feels like" temperature and the divisor is the UV index. A tap anywhere
/// calls `onClose`; swipes keep counting meanwhile.
struct WeatherScreen: View {
    let offset: Int
    let factor: Int
    let divisor: Int
    let onClose: () -> Void

    private var condition: String { offset > 0 ? "Soleado" : offset < 0 ? "Frío" : "Despejado" }

    var body: some View {
        VStack(spacing: 0) {
            Text("Mi ubicación").font(.system(size: 34)).padding(.top, 34)
            Text("\(offset)°").font(.system(size: 102, weight: .thin)).padding(.leading, 24)
            Text(condition).font(.system(size: 20, weight: .medium)).opacity(0.85)
            WeatherIcon(factor: factor, side: 150, tile: false).padding(.top, 18)
            HStack(spacing: 12) {
                tile("thermometer.medium", "SENSACIÓN TÉRMICA", "\(factor)°")
                tile("sun.max.fill", "ÍNDICE UV", "\(divisor)")
            }
            .padding(.top, 26)
            Spacer()
        }
        .foregroundColor(.white)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LinearGradient(
            colors: offset < 0
                ? [Color(red: 0.04, green: 0.07, blue: 0.19), Color(red: 0.17, green: 0.24, blue: 0.46)]
                : [Color(red: 0.16, green: 0.47, blue: 0.84), Color(red: 0.47, green: 0.73, blue: 0.95)],
            startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture(perform: onClose)
    }

    private func tile(_ symbol: String, _ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol).font(.system(size: 12, weight: .semibold)).opacity(0.6)
            Text(value).font(.system(size: 34))
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white.opacity(0.16)))
    }
}
