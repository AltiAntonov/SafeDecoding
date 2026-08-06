import Foundation
import Testing
import SafeDecoding

private struct DefaultedRecord: Decodable {
    @SafeDefault var name: String
    @SafeDefault var scores: [Int]
    @SafeDefault var age: Int
    @SafeDefault var isActive: Bool
    @SafeDefault var rating: Double
}

private struct DefaultedProfile: Decodable {
    @SafeDefault var displayName: String
}

private struct DefaultedUser: Decodable {
    let profile: DefaultedProfile
}

private struct PaymentRecord: Decodable {
    @SafeDefault var note: String
    let paymentToken: String
}

@Test
func safeDefaultPublicInitializersExposeExplicitAndNeutralValues() {
    let explicit = SafeDefault(wrappedValue: "Admin")
    let neutral = SafeDefault<String>()

    #expect(explicit.wrappedValue == "Admin")
    #expect(neutral.wrappedValue == "")
}

@Test
func safeDefaultDecodesValidStandardValues() throws {
    let data = Data(#"{"name":"Ava","scores":[1,2,3],"age":29,"isActive":true,"rating":4.5}"#.utf8)

    let result = try SafeJSONDecoder().decode(DefaultedRecord.self, from: data)

    #expect(result.value.name == "Ava")
    #expect(result.value.scores == [1, 2, 3])
    #expect(result.value.age == 29)
    #expect(result.value.isActive)
    #expect(result.value.rating == 4.5)
    #expect(result.report.issues.isEmpty)
}

@Test
func missingSafeDefaultValuesUseNeutralDefaultsWithoutIssues() throws {
    let data = Data(#"{}"#.utf8)

    let result = try SafeJSONDecoder().decode(DefaultedRecord.self, from: data)

    #expect(result.value.name == "")
    #expect(result.value.scores == [])
    #expect(result.value.age == 0)
    #expect(result.value.isActive == false)
    #expect(result.value.rating == 0)
    #expect(result.report.issues.isEmpty)
    #expect(result.report.hasIssues == false)
}

@Test
func nullSafeDefaultValuesEmitValueNotFoundIssues() throws {
    let data = Data(#"{"name":null,"scores":null,"age":null,"isActive":null,"rating":null}"#.utf8)

    let result = try SafeJSONDecoder().decode(DefaultedRecord.self, from: data)

    #expect(result.value.name == "")
    #expect(result.value.scores == [])
    #expect(result.value.age == 0)
    #expect(result.value.isActive == false)
    #expect(result.value.rating == 0)
    #expect(result.report.issues.map(\.fieldPath) == ["name", "scores", "age", "isActive", "rating"])
    #expect(result.report.issues.count == 5)
    #expect(result.report.issues.allSatisfy { $0.errorDescription.contains("DecodingError.valueNotFound") })
}

@Test
func malformedSafeDefaultValuesEmitAllIssuesInDeclarationOrder() throws {
    let data = Data(#"{"name":42,"scores":"invalid","age":"invalid","isActive":"invalid","rating":"invalid"}"#.utf8)

    let result = try SafeJSONDecoder().decode(DefaultedRecord.self, from: data)

    #expect(result.value.name == "")
    #expect(result.value.scores == [])
    #expect(result.value.age == 0)
    #expect(result.value.isActive == false)
    #expect(result.value.rating == 0)
    #expect(result.report.issues.map(\.fieldPath) == ["name", "scores", "age", "isActive", "rating"])
    #expect(result.report.issues.count == 5)
    #expect(result.report.issues.allSatisfy { $0.errorDescription.contains("DecodingError.typeMismatch") })
}

@Test
func nestedMalformedSafeDefaultValueReportsFullPath() throws {
    let data = Data(#"{"profile":{"displayName":42}}"#.utf8)

    let result = try SafeJSONDecoder().decode(DefaultedUser.self, from: data)
    let issue = try #require(result.report.issues.first)

    #expect(result.value.profile.displayName == "")
    #expect(result.report.issues.map(\.fieldPath) == ["profile.displayName"])
    #expect(issue.errorDescription.contains("Path: profile.displayName."))
}

@Test
func unwrappedPaymentTokenRemainsStrict() {
    let data = Data(#"{"note":42,"paymentToken":1234}"#.utf8)

    do {
        _ = try SafeJSONDecoder().decode(PaymentRecord.self, from: data)
        Issue.record("Expected unwrapped payment token decode to throw")
    } catch let error as DecodingError {
        guard case let .typeMismatch(type, context) = error else {
            Issue.record("Expected typeMismatch, got \(error)")
            return
        }

        #expect(String(describing: type) == "String")
        #expect(context.codingPath.map(\.stringValue) == ["paymentToken"])
    } catch {
        Issue.record("Expected DecodingError, got \(error)")
    }
}
