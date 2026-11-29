import Foundation

enum PrivacyLevel { case local, cloudOptIn }

protocol PrivacyService {
    var level: PrivacyLevel { get set }
    func export() -> Data
    func erase()
}

final class PrivacyServiceImpl: PrivacyService {
    var level: PrivacyLevel = .local
    func export() -> Data { try! JSONEncoder().encode(["export": "demo", "ts": Date().description]) }
    func erase() { UserDefaults.standard.removeObject(forKey: "aura_data") }
}
