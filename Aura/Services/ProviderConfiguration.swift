import Foundation
import Security

struct ProviderConfiguration: Codable {
    var baseURL: String
    var model: String
    var apiKey: String
    private static let service = "com.example.aura.provider"
    static func load() throws -> Self {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: "provider", kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else {
            throw RuntimeError.unavailable("Save your provider URL, model and API key in Settings.")
        }
        return try JSONDecoder().decode(Self.self, from: data)
    }
    func save() throws {
        guard let url = URL(string: baseURL), url.scheme == "https", url.host != nil, !model.isEmpty, !apiKey.isEmpty else { throw RuntimeError.unavailable("HTTPS URL, model and API key are required.") }
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: Self.service, kSecAttrAccount as String: "provider"]
        var canonical = self
        canonical.baseURL = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        canonical.apiKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        if model.contains(where: \.isWhitespace) {
            canonical.model = model.lowercased().split(whereSeparator: \.isWhitespace).joined(separator: "-")
        }
        let data = try JSONEncoder().encode(canonical)
        let attributes: [String: Any] = [kSecValueData as String: data, kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        let update = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if update == errSecItemNotFound {
            guard SecItemAdd(query.merging(attributes) { _, new in new } as CFDictionary, nil) == errSecSuccess else { throw RuntimeError.unavailable("Could not save the provider in Keychain.") }
        } else if update != errSecSuccess { throw RuntimeError.unavailable("Could not update Keychain.") }
    }
    static func erase() throws {
        let status = SecItemDelete([kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service] as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else { throw RuntimeError.unavailable("Could not remove provider credentials.") }
    }
}
