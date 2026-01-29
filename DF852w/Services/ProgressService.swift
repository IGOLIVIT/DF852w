//
//  ProgressService.swift
//  DF852w
//

import Foundation

final class ProgressService {
    static let shared = ProgressService()

    private let key = "nyx_kite_save"
    private let defaults = UserDefaults.standard

    private init() {}

    func load() -> SaveData {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode(SaveData.self, from: data) else {
            return .default
        }
        return decoded
    }

    func save(_ data: SaveData) {
        guard let encoded = try? JSONEncoder().encode(data) else { return }
        defaults.set(encoded, forKey: key)
    }
}
