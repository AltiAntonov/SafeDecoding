import SafeDecoding
import SwiftUI

struct ContentView: View {
    @State private var response: ExampleResponse?
    @State private var report = SafeDecodingReport(issues: [])
    @State private var failureMessage: String?

    var body: some View {
        NavigationStack {
            List {
                if let response {
                    Section("Recovered Response") {
                        LabeledContent(
                            "Title",
                            value: response.title.isEmpty ? "Empty string" : response.title
                        )
                        LabeledContent("Retry count", value: String(response.retryCount))
                        LabeledContent("Enabled", value: response.isEnabled ? "Yes" : "No")
                        LabeledContent("Role", value: response.role)
                        LabeledContent("Valid users", value: String(response.users.count))
                    }
                }

                Section("Captured Issues") {
                    ForEach(Array(report.issues.enumerated()), id: \.offset) { _, issue in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(issue.fieldPath)
                                .font(.headline)
                            Text(issue.errorDescription)
                                .font(.caption)
                        }
                    }
                }

                Section("Strict Boundary") {
                    Text(ExampleDecoder.strictBoundaryMessage())
                    Text("Keep authentication, payment, and permission decisions strict.")
                        .font(.caption)
                    Text("Use recovery wrappers only for fields with an explicit safe recovery policy.")
                        .font(.caption)
                }

                if let failureMessage {
                    Section("Example Error") {
                        Text(failureMessage)
                    }
                }
            }
            .navigationTitle("SafeDecoding")
            .task {
                do {
                    let result = try ExampleDecoder.decodeBundledResponse()
                    response = result.value
                    report = result.report
                } catch {
                    failureMessage = String(describing: error)
                }
            }
        }
    }
}
