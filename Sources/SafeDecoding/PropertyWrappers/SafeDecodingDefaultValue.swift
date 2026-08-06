//
//  SafeDecodingDefaultValue.swift
//  SafeDecoding
//
//  Neutral default values for safe decoding.
//  Copyright (c) 2026 Altimir Antonov.
//  Licensed under the MIT License. See LICENSE for details.
//

import Foundation

/// Supplies a neutral default value for safe decoding.
public protocol SafeDecodingDefaultValue {
    /// The neutral value to use when decoding fails.
    static var safeDecodingDefaultValue: Self { get }
}

extension String: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: String { "" }
}

extension Array: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: [Element] { [] }
}

extension Bool: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Bool { false }
}

extension Int: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Int { 0 }
}

extension Int8: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Int8 { 0 }
}

extension Int16: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Int16 { 0 }
}

extension Int32: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Int32 { 0 }
}

extension Int64: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Int64 { 0 }
}

extension UInt: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: UInt { 0 }
}

extension UInt8: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: UInt8 { 0 }
}

extension UInt16: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: UInt16 { 0 }
}

extension UInt32: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: UInt32 { 0 }
}

extension UInt64: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: UInt64 { 0 }
}

extension Float: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Float { 0 }
}

extension Double: SafeDecodingDefaultValue {
    /// The neutral safe decoding default value.
    public static var safeDecodingDefaultValue: Double { 0 }
}
