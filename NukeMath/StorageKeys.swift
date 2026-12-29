//
//  StorageKeys.swift
//  NukeMath
//
//  Created by Matthew Lonis on 12/15/26.
//

/// UserDefaults keys for what the app remembers between launches.
/// Use these with `@AppStorage` instead of retyping the strings.
nonisolated enum StorageKeys {
    /// The user's microwave wattage (Int). Missing until they save it the first time.
    static let microwaveWatts = "microwaveWatts"

    /// The box wattage chip the user picked last (Int).
    static let boxWatts = "boxWatts"

    /// The minutes wheel of the last box time (Int).
    static let boxMinutes = "boxMinutes"

    /// The seconds wheel of the last box time (Int, 0 to 55), not the whole time in seconds.
    static let boxSeconds = "boxSeconds"
}
