import Foundation
import Observation

@Observable
@MainActor
final class ConnectionState {
    var serverURL: String = APIClient.defaultServer
    var username: String = ""
    var password: String = ""

    var isConnected: Bool = false
    var serverVersion: String?
    var connectionError: String?
    var sendError: String?
    var lastAppError: AppError?

    var modelPresets: [ModelPreset] = []
    var providersResponse: ProvidersResponse? = nil
    var providerModelsIndex: [String: ProviderModel] = [:]
    var providerConfigError: String? = nil

    var themePreference: String = "auto"
}
