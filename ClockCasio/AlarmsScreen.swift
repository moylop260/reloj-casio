import SwiftUI

/// The list of alarms of the Clock app, as it looks with two alarms set:
/// one in the morning, turned off, and one in the afternoon, turned on.
/// Only the switches work, and what they are left at is forgotten as soon
/// as the list closes. A tap anywhere else calls `onClose`.
struct AlarmsScreen: View {
    let onClose: () -> Void

    private struct Alarm: Identifiable {
        let time: String
        let period: String
        let name: String
        let isOn: Bool
        var id: String { time + period }
    }

    private static let alarms = [
        Alarm(time: "10:01", period: "a.m.", name: "Wake-UP", isOn: false),
        Alarm(time: "2:06", period: "p.m.", name: "Lie-DN", isOn: true),
    ]

    /// Whether each alarm is on, for as long as the list is open.
    @State private var isOn = AlarmsScreen.alarms.map(\.isOn)

    private static let orange = Color(red: 1.0, green: 0.62, blue: 0.04)
    private static let green = Color(red: 0.19, green: 0.82, blue: 0.35)
    private static let grey = Color(red: 0.56, green: 0.56, blue: 0.58)
    private static let line = Color(white: 0.24)
    private static let chip = Color(white: 0.17)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Editar").font(.system(size: 17))
                Spacer()
                Image(systemName: "plus").font(.system(size: 20))
            }
            .foregroundColor(Self.orange)
            .frame(height: 44)
            Text("Alarmas").font(.system(size: 34, weight: .bold)).foregroundColor(.white).padding(.top, 2)
            header("Sue\u{F1}o | Despertar", symbol: "bed.double.fill").padding(.top, 14)
            HStack {
                Text("Sin alarma").font(.system(size: 42, weight: .light)).foregroundColor(Self.grey)
                Spacer()
                Text("CAMBIAR")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Self.orange)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Self.chip))
            }
            .padding(.vertical, 10)
            header("Otras", symbol: nil).padding(.top, 18)
            ForEach(Self.alarms.indices, id: \.self) { index in
                row(Self.alarms[index], isOn: $isOn[index])
            }
            Self.line.frame(height: 0.5)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .safeAreaInset(edge: .bottom, spacing: 0) { tabBar }
        .background(Color.black.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .contentShape(Rectangle())
        .onTapGesture(perform: onClose)
    }

    /// The title of a group of alarms, over a hairline.
    private func header(_ title: String, symbol: String?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol).font(.system(size: 15, weight: .semibold)) }
                Text(title).font(.system(size: 20, weight: .semibold))
            }
            .foregroundColor(.white)
            Self.line.frame(height: 0.5)
        }
    }

    private func row(_ alarm: Alarm, isOn: Binding<Bool>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Self.line.frame(height: 0.5)
            HStack {
                VStack(alignment: .leading, spacing: -4) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(alarm.time).font(.system(size: 60, weight: .light))
                        Text(alarm.period).font(.system(size: 32, weight: .light))
                    }
                    Text(alarm.name).font(.system(size: 15))
                }
                .foregroundColor(isOn.wrappedValue ? .white : Self.grey)
                Spacer()
                Toggle("", isOn: isOn).labelsHidden().toggleStyle(.switch).tint(Self.green)
            }
            .padding(.vertical, 8)
        }
    }

    /// The bar at the bottom, with the tab of the alarms selected.
    private var tabBar: some View {
        HStack(alignment: .bottom, spacing: 0) {
            tab("Reloj mundial", symbol: "globe", selected: false)
            tab("Alarmas", symbol: "alarm.fill", selected: true)
            tab("Cron\u{F3}metro", symbol: "stopwatch.fill", selected: false)
            tab("Temporizadores", symbol: "timer", selected: false)
        }
        .padding(.top, 7)
        .padding(.bottom, 2)
        .background(Color(white: 0.07).ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Self.line.frame(height: 0.5) }
    }

    private func tab(_ title: String, symbol: String, selected: Bool) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol).font(.system(size: 23)).frame(height: 28)
            Text(title).font(.system(size: 10, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
        }
        .foregroundColor(selected ? Self.orange : Self.grey)
        .frame(maxWidth: .infinity)
    }
}
