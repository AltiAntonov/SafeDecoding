import Foundation
import SafeDecoding

enum ExampleDecoder {
    static func decodeBundledResponse() throws -> (
        value: ExampleResponse,
        report: SafeDecodingReport
    ) {
        guard let url = Bundle.main.url(
            forResource: "dirty-response",
            withExtension: "json"
        ) else {
            throw CocoaError(.fileNoSuchFile)
        }

        let result = try SafeJSONDecoder().decode(
            ExampleResponse.self,
            from: Data(contentsOf: url)
        )
        DecodingIssueLogger.log(result.report)
        return result
    }

    static func strictBoundaryMessage() -> String {
        let data = Data(
            #"{"accessToken":42,"paymentAmount":"free","permissionGranted":"yes"}"#.utf8
        )

        do {
            _ = try JSONDecoder().decode(StrictAuthorization.self, from: data)
            return "Unexpectedly accepted malformed sensitive values."
        } catch {
            return "Strict decoding rejected malformed auth, payment, and permission values."
        }
    }
}
