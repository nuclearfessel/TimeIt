import Foundation
import TimeItCore

/// Reads and writes the same UserDefaults keys the Flutter app used
/// (shared_preferences prefixes every key with `flutter.`), so a native build
/// installed over the Flutter one finds the user's timers and settings.
final class FlutterCompatStore: NSObject, KeyValueStore {
    private let defaults = UserDefaults.standard

    private func k(_ key: String) -> String { "flutter." + key }

    func getString(key: String) -> String? {
        defaults.string(forKey: k(key))
    }

    func getBoolean(key: String) -> KotlinBoolean? {
        guard defaults.object(forKey: k(key)) != nil else { return nil }
        return KotlinBoolean(bool: defaults.bool(forKey: k(key)))
    }

    func getInt(key: String) -> KotlinInt? {
        guard defaults.object(forKey: k(key)) != nil else { return nil }
        return KotlinInt(int: Int32(truncatingIfNeeded: defaults.integer(forKey: k(key))))
    }

    func putString(key: String, value: String) {
        defaults.set(value, forKey: k(key))
    }

    func putBoolean(key: String, value: Bool) {
        defaults.set(value, forKey: k(key))
    }

    func putInt(key: String, value: Int32) {
        defaults.set(Int(value), forKey: k(key))
    }
}
