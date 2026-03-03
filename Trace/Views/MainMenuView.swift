import SwiftUI

struct MainMenuView: View {
    var createWorkNote: () -> Void
    var createPersonalNote: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trace")
                .font(.system(size: 29, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.25, green: 0.16, blue: 0.09))
                .shadow(color: .white.opacity(0.25), radius: 0, x: 0, y: 1)

            Text("Choose account and create a new note.")
                .font(.system(size: 13, weight: .medium, design: .serif))
                .foregroundStyle(Color(red: 0.42, green: 0.30, blue: 0.20))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 10) {
                Button(action: createWorkNote) {
                    Label("New Work Note", systemImage: "briefcase")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                }
                .buttonStyle(JournalButtonStyle(primary: true))

                Button(action: createPersonalNote) {
                    Label("New Personal Note", systemImage: "person")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 4)
                }
                .buttonStyle(JournalButtonStyle(primary: false))
            }
        }
        .padding(16)
        .frame(width: 320)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.95, green: 0.91, blue: 0.83),
                            Color(red: 0.91, green: 0.84, blue: 0.73)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color(red: 0.56, green: 0.44, blue: 0.29).opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.22), radius: 10, y: 5)
        )
    }
}

private struct JournalButtonStyle: ButtonStyle {
    let primary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold, design: .serif))
            .foregroundStyle(primary ? Color(red: 0.27, green: 0.17, blue: 0.10) : Color(red: 0.36, green: 0.25, blue: 0.15))
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: primary
                                ? [Color(red: 0.89, green: 0.75, blue: 0.52), Color(red: 0.79, green: 0.62, blue: 0.40)]
                                : [Color(red: 0.93, green: 0.86, blue: 0.74), Color(red: 0.86, green: 0.77, blue: 0.63)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.black.opacity(0.18), lineWidth: 0.7)
                    )
            )
            .shadow(color: .black.opacity(configuration.isPressed ? 0.10 : 0.18), radius: configuration.isPressed ? 2 : 4, y: configuration.isPressed ? 1 : 2)
            .scaleEffect(configuration.isPressed ? 0.992 : 1)
    }
}

#Preview {
    MainMenuView(createWorkNote: {}, createPersonalNote: {})
        .padding()
}
