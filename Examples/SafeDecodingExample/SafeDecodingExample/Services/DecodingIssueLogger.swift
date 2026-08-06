import OSLog
import SafeDecoding

enum DecodingIssueLogger {
    private static let logger = Logger(
        subsystem: "com.altimirantonov.SafeDecodingExample",
        category: "API Decoding"
    )

    static func log(_ report: SafeDecodingReport) {
        // Never log raw API payloads, credentials, or secrets.
        for issue in report.issues {
            logger.warning(
                "Safe decode at \(issue.fieldPath, privacy: .public): \(issue.errorDescription, privacy: .public)"
            )
        }
    }
}
