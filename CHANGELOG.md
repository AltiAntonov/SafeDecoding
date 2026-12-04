# Changelog

All notable changes to this project will be documented in this file.

## 0.8.0

### Added

- `@SafeDefault` and `SafeDecodingDefaultValue` for explicit neutral defaults. Missing keys default silently; explicit nulls and malformed values default and record a diagnostic.
- A SwiftUI example app for iOS 17 and macOS 14 that demonstrates recovery, reporting, and strict decoding boundaries.
- CI builds the example for macOS and the iOS Simulator.

### Changed

- The README distinguishes neutral defaults from application-owned fallbacks and documents private logging and strict fields.

### Breaking Changes

- None. Existing wrappers, issue paths, and strict decoding behavior are unchanged.

## 0.7.0

### Added

- clearer wrapper-selection guidance in the README, including when to stay strict
- explicit documentation of stable `fieldPath` formatting expectations for object keys and array indexes

### Changed

- public documentation and doc comments now frame `0.7.0` as the pre-`1.0` stabilization release
- wrapper and report guidance is now aligned around explicit recovery boundaries rather than feature-by-feature discovery

### Breaking Changes

- None. `0.7.0` is a stabilization release and is source-compatible with `0.6.0`.

## 0.6.0

### Added

- `@LossySafeDecodable` for opt-in lossy array decoding on specific model fields
- indexed issue reporting for skipped array elements, including paths such as `users.1.id`
- `SafeJSONDecoder` coverage for lossy-array report capture and strict-array control behavior

### Changed

- README now documents lossy array decoding and makes the strict-array boundary explicit
- collection recovery is now field-scoped and observable through `SafeDecodingReport`

### Breaking Changes

- None. `0.6.0` is source-compatible with `0.5.0`.

## 0.5.0

### Added

- nested Swift Testing coverage for `@SafeDecodable` and `@SafeFallbackDecodable`, including wrapped enum mismatches inside child models
- nested `SafeJSONDecoder` coverage for full report paths and strict nested failure boundaries

### Changed

- README now documents nested wrapped-field recovery and makes the wrapped-vs-strict nested decode boundary explicit
- diagnostics and report-path behavior are now regression-tested for nested payload drift scenarios

### Breaking Changes

- None. `0.5.0` is source-compatible with `0.4.0`.

## 0.4.0

### Added

- `SafeJSONDecoder` as the first app-level safe JSON decoding entry point
- support for injecting a configured `JSONDecoder` into `SafeJSONDecoder`

### Changed

- README now presents `SafeJSONDecoder` as the recommended app-level API and `SafeDecodingDiagnostics.capture` as the lower-level reporting API

### Breaking Changes

- None. `0.4.0` is source-compatible with `0.3.1`.

## 0.3.1

### Fixed

- stabilized safe decoding issue descriptions across platforms by avoiding platform-dependent `DecodingError` stringification
- fixed GitHub CI failures in report tests caused by macOS and Linux formatting `DecodingError` differently

### Breaking Changes

- None. `0.3.1` is source-compatible with `0.3.0`.

## 0.3.0

### Added

- `SafeDecodingReport` for structured access to issues emitted during a scoped decode
- `SafeDecodingDiagnostics.capture` for capturing decoded values and reports together

### Changed

- docs now show how to inspect `report.issues` instead of relying only on placeholder print output

### Breaking Changes

- None. `0.3.0` is additive and source-compatible with `0.2.0`.

## 0.2.0

### Added

- `SafeDecodingFallbackProvider` for typed fallback values on required decoded fields
- `@SafeFallbackDecodable` for fallback-backed decoding that preserves model decoding when a present value is malformed
- README documentation for the new typed fallback-backed API, including dirty JSON examples and unreleased installation guidance

### Changed

- release metadata and roadmap notes now describe `0.2.0` as an additive, non-breaking update from `0.1.0`

### Breaking Changes

- None. `0.2.0` is source-compatible with `0.1.0` and adds the fallback-backed API without removing or renaming existing surface area.

## 0.1.0

### Added

- initial `SafeDecoding` package scaffold
- `@SafeDecodable` for optional safe field decoding
- missing-key support for optional wrapped fields
- placeholder safe decoding diagnostics
- Swift Testing coverage for the initial wrapper behavior
