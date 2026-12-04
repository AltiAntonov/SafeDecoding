//
//  KeyedDecodingContainer+SafeDefault.swift
//  SafeDecoding
//
//  Safe wrapper decode helpers for inferred neutral default values.
//  Copyright (c) 2026 Altimir Antonov.
//  Licensed under the MIT License. See LICENSE for details.
//

import Foundation

public extension KeyedDecodingContainer {
    /// Decodes a `SafeDefault` wrapper and supplies its neutral default when the key is absent.
    ///
    /// - Parameters:
    ///   - type: The wrapper type to decode.
    ///   - key: The key to decode from.
    /// - Returns: A decoded wrapper, or a neutral-default wrapper when the key is missing.
    /// - Throws: Any error thrown while obtaining a decoder for a present key.
    func decode<Value>(
        _ type: SafeDefault<Value>.Type,
        forKey key: Key
    ) throws -> SafeDefault<Value>
    where Value: Decodable & SafeDecodingDefaultValue {
        guard contains(key) else {
            return SafeDefault<Value>()
        }

        return try SafeDefault<Value>(from: superDecoder(forKey: key))
    }
}
