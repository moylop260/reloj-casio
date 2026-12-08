import SwiftUI

/// A conversation in the style of the Messages app that asks for a number,
/// as a survey by text message would, and thanks for the answer. The range
/// in the question is only wording: any number is taken.
struct SurveyChat: View {
    private static let question = "Encuesta: responde nivel de satisfacci\u{F3}n del 1 al 12"
    /// The longest answer, in digits.
    private static let maxDigits = 4
    private static let thanks = "Recibido, gracias"

    /// Called with every number sent, as soon as it is sent.
    let onAnswer: (Int) -> Void
    let onClose: () -> Void

    private struct Message: Identifiable {
        let id = UUID()
        let text: String
        let mine: Bool
    }

    @State private var messages = [Message(text: SurveyChat.question, mine: false)]
    @State private var draft = ""
    @FocusState private var typing: Bool

    private static let blue = Color(red: 0.0, green: 0.48, blue: 1.0)
    private static let grey = Color(red: 0.914, green: 0.914, blue: 0.922)

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollViewReader { scroll in
                ScrollView {
                    LazyVStack(spacing: 4) {
                        Text("Mensaje de texto").font(.caption2).foregroundColor(.gray).padding(.vertical, 8)
                        ForEach(messages) { message in
                            bubble(message).id(message.id)
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .onChange(of: messages.count) { _ in
                    withAnimation { scroll.scrollTo(messages.last?.id, anchor: .bottom) }
                }
            }
            inputBar
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onAppear { typing = true }
    }

    /// The bar on top: a way back, and the sender under its picture.
    private var header: some View {
        ZStack {
            VStack(spacing: 3) {
                Image(systemName: "person.fill")
                    .font(.system(size: 26))
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(LinearGradient(colors: [Color(white: 0.72), Color(white: 0.55)],
                                                             startPoint: .top, endPoint: .bottom)))
                Text("Encuesta").font(.caption).foregroundColor(.black)
            }
            HStack {
                Button(action: onClose) {
                    Image(systemName: "chevron.left").font(.system(size: 22, weight: .medium))
                        .frame(width: 44, height: 44)
                }
                .foregroundColor(Self.blue)
                Spacer()
            }
        }
        .padding(.horizontal, 6)
        .padding(.bottom, 6)
        .background(Color(white: 0.97).ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) { Color(white: 0.82).frame(height: 0.5) }
    }

    private func bubble(_ message: Message) -> some View {
        Text(message.text)
            .font(.body)
            .foregroundColor(message.mine ? .white : .black)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(message.mine ? Self.blue : Self.grey))
            .frame(maxWidth: 280, alignment: message.mine ? .trailing : .leading)
            .frame(maxWidth: .infinity, alignment: message.mine ? .trailing : .leading)
    }

    /// The field at the bottom, with its send button once there is text.
    private var inputBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "plus")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Color(white: 0.45))
                .frame(width: 34, height: 34)
                .background(Circle().fill(Self.grey))
            HStack(spacing: 4) {
                TextField("iMessage", text: $draft)
                    .keyboardType(.numberPad)
                    .focused($typing)
                    .onChange(of: draft) { text in
                        if text.count > Self.maxDigits { draft = String(text.prefix(Self.maxDigits)) }
                    }
                    .foregroundColor(.black)
                if !draft.isEmpty {
                    Button(action: send) {
                        Image(systemName: "arrow.up.circle.fill").font(.system(size: 28))
                    }
                    .foregroundColor(Self.blue)
                }
            }
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .frame(minHeight: 36)
            .overlay(Capsule().stroke(Color(white: 0.8), lineWidth: 1))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
    }

    /// Sends the draft: whatever number it is, it is taken and thanked for.
    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        draft = ""
        messages.append(Message(text: text, mine: true))
        if let answer = Int(text) { onAnswer(answer) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            messages.append(Message(text: Self.thanks, mine: false))
        }
    }
}
