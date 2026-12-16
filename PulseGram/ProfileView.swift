import SwiftUI

struct ProfileView: View {
    let userId: Int64
    let avatarFileId: String?

    var body: some View {
        List {
            Section("PulseGram") {
                LabeledContent("ID", value: "\(userId)")

                LabeledContent(
                    "Дата-центр",
                    value: avatarFileId.map {
                        TelegramInfo.detectDataCenter(fromProfilePhotoFileId: $0)
                    } ?? "Нет аватарки"
                )

                LabeledContent(
                    "Примерная дата регистрации",
                    value: TelegramInfo.estimateRegistrationDate(userId: userId)
                )
            }
        }
        .navigationTitle("Профиль")
    }
}
