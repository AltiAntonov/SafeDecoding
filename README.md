<div align="center">
  <h1>SafeDecoding</h1>
  <p><strong>Resilient JSON decoding for Swift Decodable models when real-world payloads are messy.</strong></p>
  <p>
    <a href="https://swiftpackageindex.com/AltiAntonov/SafeDecoding">
      <img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FAltiAntonov%2FSafeDecoding%2Fbadge%3Ftype%3Dswift-versions" alt="Swift version compatibility">
    </a>
    <a href="https://swiftpackageindex.com/AltiAntonov/SafeDecoding">
      <img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FAltiAntonov%2FSafeDecoding%2Fbadge%3Ftype%3Dplatforms" alt="Platform compatibility">
    </a>
    <img src="https://img.shields.io/badge/License-MIT-34C759" alt="MIT License">
    <a href="https://github.com/AltiAntonov/SafeDecoding/actions/workflows/swift.yml"><img src="https://github.com/AltiAntonov/SafeDecoding/actions/workflows/swift.yml/badge.svg" alt="Swift workflow"></a>
  </p>
  <p>
    <a href="#features">Features</a> ·
    <a href="#installation">Installation</a> ·
    <a href="#quick-start">Quick Start</a> ·
    <a href="#when-to-use">When To Use</a> ·
    <a href="#good-fits">Good Fits</a> ·
    <a href="#weaker-fits">Weaker Fits</a> ·
    <a href="#runtime-semantics">Runtime Semantics</a> ·
    <a href="#documentation">Documentation</a> ·
    <a href="#testing">Testing</a>
  </p>
</div>

## Features

- `@SafeDecodable` for optional field failure isolation
- `@SafeDefault` for opt-in neutral defaults such as an empty string, zero, or `false`
- `@LossySafeDecodable` for opt-in lossy array recovery
- `SafeDecodingFallbackProvider` for typed fallback values on required fields
- `@SafeFallbackDecodable` for fallback-backed required-value decoding
- `SafeJSONDecoder` for app-level JSON decode plus report capture
- missing safe fields decode to `nil`
- broken safe fields do not fail the whole model
- broken fallback-backed fields emit placeholder diagnostics and use the provider value
- placeholder diagnostics for decode issues shipped in `0.1.0` and carried through the released `0.3.x` line

The current public API is intentionally centered on:

- `SafeDecodable`
- `SafeDefault`
- `SafeDecodingDefaultValue`
- `LossySafeDecodable`
- `SafeDecodingFallbackProvider`
- `SafeFallbackDecodable`
- `SafeJSONDecoder`
- `SafeDecodingReport`
- `SafeDecodingDiagnostics`
- `SafeDecodingIssue`

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/AltiAntonov/SafeDecoding.git", from: "0.8.0")
]
```

Then add the product to your target:

```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "SafeDecoding", package: "SafeDecoding")
    ]
)
```

## Quick Start

```swift
import SafeDecoding

enum UnknownRoleFallback: SafeDecodingFallbackProvider {
    static let fallbackValue = "unknown"
}

struct User: Decodable {
    let id: Int
    @SafeDecodable var name: String?
    @SafeFallbackDecodable<UnknownRoleFallback> var role: String
}
```

If `name` is missing or malformed, decoding still succeeds and `name` becomes `nil`.
If `role` is present but malformed, decoding still succeeds and `role` becomes `"unknown"`.

For example, this dirty payload still decodes:

```json
{
  "id": 7,
  "name": 404,
  "role": 42
}
```

`name` falls back to `nil`, while `role` falls back to the typed provider value.

## Choosing The API

Use the wrapper that matches the recovery boundary you actually want:

- `@SafeDecodable`
  Use when one optional-like value may be missing or malformed, and `nil` is the correct recovery.
- `@SafeDefault`
  Use when a neutral value is correct; no fallback provider is needed for supported types.
- `@SafeFallbackDecodable`
  Use when one required value must stay usable, and you want a typed fallback such as `"unknown"`, `"ZZ"`, or an enum case.
- `@LossySafeDecodable`
  Use when one array field should preserve valid elements and skip malformed ones.
- `SafeJSONDecoder`
  Use when you want the decoded value and `SafeDecodingReport` in one call.
- Strict decoding
  Use plain values and plain arrays when malformed data should still fail the decode.

This is the intended `1.0` mental model: wrappers mark recovery boundaries explicitly in the model, while unwrapped values remain strict.

## Neutral Defaults

```swift
import SafeDecoding

struct Response: Decodable {
    @SafeDefault var title: String
    @SafeDefault var items: [String]
    @SafeDefault var retryCount: Int
    @SafeDefault var isEnabled: Bool
}
```

These fields recover to an empty string, an empty array, zero, and `false`, respectively. Missing keys default silently. An explicit `null` or malformed value defaults and records an issue when diagnostics are captured. A malformed array defaults as a whole; use `@LossySafeDecodable` to preserve valid elements instead. Use `@SafeFallbackDecodable` when you need an app-specific value.

Keep credentials, identities, money and currency, authorization decisions, permissions, and entitlements strict. Dates have no universal neutral value: keep them strict unless your app explicitly defines, documents, and tests a suitable fallback.

## Nested Models

Nested wrapped fields recover the same way as top-level wrapped fields.

```swift
import SafeDecoding

enum UnknownRoleFallback: SafeDecodingFallbackProvider {
    static let fallbackValue = "unknown"
}

enum Visibility: String, Decodable {
    case `public`
    case `private`
}

struct Profile: Decodable {
    @SafeDecodable var name: String?
    @SafeFallbackDecodable<UnknownRoleFallback> var role: String
}

struct Preferences: Decodable {
    @SafeDecodable var visibility: Visibility?
}

struct User: Decodable {
    let id: Int
    let profile: Profile
    let preferences: Preferences
}
```

Dirty nested payload:

```json
{
  "id": 7,
  "profile": {
    "name": 404,
    "role": 42
  },
  "preferences": {
    "visibility": "friends-only"
  }
}
```

Safe decode plus report:

```swift
let result = try SafeJSONDecoder().decode(User.self, from: data)

result.value.profile.name // nil
result.value.profile.role // "unknown"
result.value.preferences.visibility // nil

result.report.issues.map(\.fieldPath)
// ["profile.name", "profile.role", "preferences.visibility"]
```

Strict nested fields are still strict. If a nested property is not wrapped and its decode fails, `SafeJSONDecoder` rethrows the underlying `DecodingError` instead of reconstructing a partial model.

## Lossy Arrays

Use `@LossySafeDecodable` when one specific array field should preserve valid elements instead of failing the whole payload because one entry is malformed.

```swift
import SafeDecoding

struct User: Decodable {
    let id: Int
    let name: String
}

struct Response: Decodable {
    @LossySafeDecodable var users: [User]
}
```

Dirty list payload:

```json
{
  "users": [
    { "id": 1, "name": "Ava" },
    { "id": "oops", "name": "Broken" },
    { "id": 2, "name": "Noah" }
  ]
}
```

Safe decode plus report:

```swift
let result = try SafeJSONDecoder().decode(Response.self, from: data)

result.value.users
// [User(id: 1, name: "Ava"), User(id: 2, name: "Noah")]

result.report.issues.map(\.fieldPath)
// ["users.1.id"]
```

`@LossySafeDecodable` is field-scoped and opt-in. Plain `[User]` remains strict and still throws if any element is malformed.

`SafeDecodingIssue.fieldPath` is intended to stay stable for adopters: object keys are dot-joined, and array elements use numeric indexes such as `users.1.id`.

## Safe JSON Decoder

Use `SafeJSONDecoder` as the app-level entry point when you want the decoded value and a structured report in one call.

```swift
let result = try SafeJSONDecoder().decode(User.self, from: data)

let user = result.value
let report = result.report
```

`SafeJSONDecoder` is a convenience wrapper around `JSONDecoder` and `SafeDecodingDiagnostics.capture`. It does not implement a custom decoder and it does not reconstruct partial models when standard `Decodable` initialization fails.

You can inject a configured `JSONDecoder`:

```swift
let decoder = JSONDecoder()
decoder.keyDecodingStrategy = .convertFromSnakeCase

let safeDecoder = SafeJSONDecoder(jsonDecoder: decoder)
let result = try safeDecoder.decode(User.self, from: data)
```

## Reports

Use `SafeDecodingDiagnostics.capture` when you want structured issue inspection around an existing decode call. `0.3.0` introduced the structured report API, and `0.3.1` stabilized the issue formatting. `SafeJSONDecoder` is the higher-level convenience wrapper for app code that wants the same report alongside the decoded value.

```swift
let result = try SafeDecodingDiagnostics.capture {
    try JSONDecoder().decode(User.self, from: data)
}

let user = result.value
let report = result.report

if report.hasIssues {
    for issue in report.issues {
        print(issue.fieldPath, issue.errorDescription)
    }
}
```

This keeps the decoded model usable while giving the caller explicit access to the recovered-field issues.

### Logging Recovered Fields

Send the report to your app's logger rather than logging the response body. Treat field paths and decoder descriptions as private because they can include dynamic keys or application data.

```swift
import OSLog
import SafeDecoding

let logger = Logger(subsystem: "com.example.api", category: "SafeDecoding")
let result = try SafeJSONDecoder().decode(Response.self, from: data)
for issue in result.report.issues {
    logger.warning("Recovered field: \(issue.fieldPath, privacy: .private)")
}
```

Do not log raw payloads, tokens, personal information, or payment details.

## Typed Fallbacks

Use `SafeDecodingFallbackProvider` when the field is required by your model shape but upstream data is noisy.

```swift
import SafeDecoding

enum UnknownCountryFallback: SafeDecodingFallbackProvider {
    static let fallbackValue = "ZZ"
}

struct Shipment: Decodable {
    let id: String
    @SafeFallbackDecodable<UnknownCountryFallback> var destinationCountryCode: String
}
```

Dirty vendor payload:

```json
{
  "id": "shp_4815",
  "destinationCountryCode": 404
}
```

Decoded result:

```swift
let shipment = try JSONDecoder().decode(Shipment.self, from: data)
shipment.destinationCountryCode // "ZZ"
```

The fallback provider is explicit and typed, so the call site makes the recovery behavior visible in the model declaration instead of burying it in custom decoding code.

## When To Use

Use `SafeDecoding` when:

- you consume third-party or drift-prone APIs
- one broken field should not discard the whole payload
- you want typed defaults for required fields without writing custom `init(from:)`
- you want to stay in the `Codable` model

## Good Fits

- third-party APIs with inconsistent optional field quality
- apps that want to preserve valid model data instead of failing the whole decode
- codebases that prefer a small wrapper-based entry point over manual parsing
- models that need explicit fallback values such as `"unknown"`, `"ZZ"`, or sentinel enums
- teams that want placeholder diagnostics today and richer reporting later

## Weaker Fits

- strict backend contracts you fully control
- schema validation workflows
- rich reporting pipelines that need more than placeholder diagnostics
- cases where silent fallback values would hide contract breakage you should fail fast on

## Runtime Semantics

- `@SafeDecodable` is scoped to optional-like wrapped values
- `@LossySafeDecodable` is scoped to array fields and skips malformed elements
- `@SafeFallbackDecodable` uses the decoded value when decoding succeeds
- if a fallback-backed field is present but malformed, a placeholder diagnostic is emitted and the provider value is used
- the `0.3.0` reporting API is additive and non-breaking relative to `0.2.0`, and `0.3.1` keeps that surface stable
- missing safe fields decode to `nil`
- broken safe fields emit a placeholder diagnostic and fall back to `nil`
- nested wrapped fields recover and report full dot paths such as `profile.name`
- lossy array issues report indexed paths such as `users.1.id`
- missing lossy array fields recover to `[]`
- non-array values on lossy array fields recover to `[]` with one field-level issue
- nested strict fields still fail normal decoding
- diagnostics are intentionally lightweight; structured reports expose recoverable issues without changing strict `Decodable` failure boundaries

## Stabilization Notes

`0.7.0` clarified explicit recovery boundaries. `0.8.0` adds neutral defaults without changing the existing behavior of unwrapped properties or the other wrappers.

## Documentation

`README.md` is the primary package documentation for the currently shipped package surface.

Swift Package Index metadata is configured in `.spi.yml` so the package page can reflect the current target and author metadata cleanly.

## Example App

Open [SafeDecodingExample.xcodeproj](Examples/SafeDecodingExample/SafeDecodingExample.xcodeproj) and run the `SafeDecodingExample` scheme on iOS 17+ or macOS 14+. The app uses bundled sample data to demonstrate neutral defaults, typed fallbacks, lossy arrays, report logging, and strict authorization decoding.

## Testing

`0.1.0` ships with Swift Testing coverage for valid values, missing keys, broken values, and diagnostic capture.
`0.2.0` extends that coverage to typed fallback-backed decoding behavior, `0.3.0` adds report capture coverage that `0.3.1` keeps stable, `0.4.0` covers the `SafeJSONDecoder` entry point, `0.5.0` adds nested wrapper and nested report-path regression coverage, and `0.6.0` adds lossy array recovery and indexed issue-path coverage.
