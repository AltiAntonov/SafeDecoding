//
//  SafeDefault.swift
//  SafeDecoding
//
//  Property wrapper for decoding with an inferred neutral default value.
//  Copyright (c) 2026 Altimir Antonov.
//  Licensed under the MIT License. See LICENSE for details.
//

import Foundation

/// A property wrapper that decodes values with their neutral safe decoding default.
@propertyWrapper
public struct SafeDefault<Value> where Value: Decodable & SafeDecodingDefaultValue {
    /// The decoded value, or its neutral default when decoding fails.
    public var wrappedValue: Value

    /// Creates a wrapper with an already decoded value.
    ///
    /// - Parameter wrappedValue: The value to expose from the wrapper.
    public init(wrappedValue: Value) {
        self.wrappedValue = wrappedValue
    }

    /// Creates a wrapper initialized with the value's neutral safe decoding default.
    public init() {
        self.wrappedValue = Value.safeDecodingDefaultValue
    }
}

extension SafeDefault: Decodable {
    /// Decodes the wrapped value and falls back to its neutral default on failure.
    ///
    /// - Parameter decoder: The decoder for the wrapped property.
    public init(from decoder: Decoder) throws {
        var isNull = false

        do {
            let container = try decoder.singleValueContainer()
            isNull = container.decodeNil()
            self.wrappedValue = try container.decode(Value.self)
        } catch {
            let fallbackPath = decoder.codingPath.isEmpty
                ? "<root>"
                : decoder.codingPath.map(\.stringValue).joined(separator: ".")
            let fieldPath = SafeDecodingDiagnostics.normalizedFieldPath(
                from: decoder.codingPath,
                fallbackPath: fallbackPath
            )
            let diagnosticError: Error

            if isNull, case let DecodingError.typeMismatch(type, context) = error {
                diagnosticError = DecodingError.valueNotFound(type, context)
            } else {
                diagnosticError = error
            }

            SafeDecodingDiagnostics.emit(
                SafeDecodingIssue(
                    fieldPath: fieldPath,
                    errorDescription: SafeDecodingDiagnostics.description(
                        for: diagnosticError,
                        fallbackPath: fieldPath
                    )
                )
            )
            self.wrappedValue = Value.safeDecodingDefaultValue
        }
    }
}

extension SafeDefault: Sendable where Value: Sendable {}
