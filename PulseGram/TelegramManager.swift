import Foundation
import TDLibKit

final class TelegramManager: ObservableObject {
    static let shared = TelegramManager()

    private let manager = TDLibClientManager()
    private var client: TDLibClient?

    @Published var status = "Не запущен"

    private init() {}

    func start() {
        status = "Создаю клиента TDLib..."

        client = manager.createClient { [weak self] data, _ in
            self?.status = "TDLib прислал обновление (\(data.count) байт)"
        }

        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!

        let dbDir = appSupport.appendingPathComponent("tdlib", isDirectory: true)
        let filesDir = dbDir.appendingPathComponent("files", isDirectory: true)

        try? FileManager.default.createDirectory(
            at: dbDir,
            withIntermediateDirectories: true
        )
        try? FileManager.default.createDirectory(
            at: filesDir,
            withIntermediateDirectories: true
        )

        let params = TdlibParameters(
            apiId: Int32("API_ID_PLACEHOLDER") ?? 0,
            apiHash: "API_HASH_PLACEHOLDER",
            systemLanguageCode: "ru",
            deviceModel: "iPhone",
            systemVersion: "iOS",
            applicationVersion: "1.0",
            databaseDirectory: dbDir.path,
            filesDirectory: filesDir.path,
            useMessageDatabase: true,
            useSecretChats: false,
            useTestDc: false,
            enableStorageOptimizer: true
        )

        Task {
            do {
                try await client?.send(query: .setTdlibParameters(parameters: params))
                await MainActor.run {
                    self.status = "Параметры TDLib отправлены"
                }
            } catch {
                await MainActor.run {
                    self.status = "Ошибка: \(error)"
                }
            }
        }
    }
}
