import Foundation

struct AvatarConfig: Codable, Equatable {
    var noggin: String
    var face: String
    var accessory: String

    static let `default` = AvatarConfig(
        noggin: AvatarDefaults.noggin,
        face: AvatarDefaults.face,
        accessory: AvatarDefaults.accessory
    )
}

enum AvatarUnlock {
    static func isUnlocked(requires: String?, unlocked: Set<String>) -> Bool {
        guard let requires else { return true }
        return unlocked.contains(requires)
    }
}
