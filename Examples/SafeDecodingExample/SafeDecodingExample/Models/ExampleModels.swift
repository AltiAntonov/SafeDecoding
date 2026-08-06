import SafeDecoding

enum UnknownRoleFallback: SafeDecodingFallbackProvider {
    static let fallbackValue = "unknown"
}

struct ExampleUser: Decodable, Identifiable {
    let id: Int
    @SafeDecodable var nickname: String?
}

struct ExampleResponse: Decodable {
    @SafeDefault var title: String
    @SafeDefault var retryCount: Int
    @SafeDefault var isEnabled: Bool
    @SafeFallbackDecodable<UnknownRoleFallback> var role: String
    @LossySafeDecodable var users: [ExampleUser]
}

struct StrictAuthorization: Decodable {
    let accessToken: String
    let paymentAmount: Int
    let permissionGranted: Bool
}
