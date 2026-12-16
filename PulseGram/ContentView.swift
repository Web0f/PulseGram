import SwiftUI

struct ContentView: View {
    @StateObject private var manager = TelegramManager.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("PulseGram")
                    .font(.largeTitle)
                    .bold()

                Text(manager.status)
                    .multilineTextAlignment(.center)
                    .padding()

                Button("Запустить TDLib") {
                    manager.start()
                }
                .buttonStyle(.borderedProminent)

                NavigationLink("Пример профиля") {
                    ProfileView(userId: 123456789, avatarFileId: nil)
                }
            }
            .padding()
        }
    }
}
