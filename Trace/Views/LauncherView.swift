import SwiftUI

struct LauncherView: View {
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.35, green: 0.22, blue: 0.12),
                                Color(red: 0.22, green: 0.14, blue: 0.08)
                            ],
                            center: .topLeading,
                            startRadius: 6,
                            endRadius: 46
                        )
                    )
                    .overlay(
                        Circle()
                            .stroke(Color(red: 0.61, green: 0.45, blue: 0.31).opacity(0.45), lineWidth: 1)
                    )
                    .overlay(
                        Circle()
                            .fill(Color.white.opacity(0.12))
                            .blur(radius: 8)
                            .offset(x: -10, y: -12)
                            .mask(Circle().inset(by: 9))
                    )
                    .frame(width: 56, height: 56)
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 5)

                Image("LauncherIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
            }
            .padding(4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open Trace Menu")
    }
}

#Preview {
    LauncherView(onTap: {})
        .frame(width: 64, height: 64)
}
