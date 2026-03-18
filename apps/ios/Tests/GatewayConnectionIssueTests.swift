import Testing
@testable import OpenClaw

@Suite(.serialized) struct GatewayConnectionIssueTests {
    @Test func detectsTokenMissing() {
        let issue = GatewayConnectionIssue.detect(from: "unauthorized: gateway token missing")
        #expect(issue == .tokenMissing)
        #expect(issue.needsAuthToken)
    }

    @Test func detectsUnauthorized() {
        let issue = GatewayConnectionIssue.detect(from: "Gateway error: unauthorized role")
        #expect(issue == .unauthorized)
        #expect(issue.needsAuthToken)
    }

    @Test func detectsPairingWithRequestId() {
        let issue = GatewayConnectionIssue.detect(from: "pairing required (requestId: abc123)")
        #expect(issue == .pairingRequired(requestId: "abc123"))
        #expect(issue.needsPairing)
        #expect(issue.requestId == "abc123")
    }

    @Test func detectsNetworkError() {
        let issue = GatewayConnectionIssue.detect(from: "Gateway error: Connection refused")
        #expect(issue == .network)
    }

    @Test func detectsDeviceSignatureInvalid() {
        let issue = GatewayConnectionIssue.detect(from: "Gateway error: connect to gateway @ wss://example.proxy.runpod.net:443: device signature invalid")
        #expect(issue == .deviceSignatureInvalid)
        #expect(issue.needsAuthToken)
        #expect(!issue.needsPairing)
    }

    @Test func detectsDeviceSignatureExpired() {
        let issue = GatewayConnectionIssue.detect(from: "Gateway error: device signature expired")
        #expect(issue == .deviceSignatureInvalid)
        #expect(issue.needsAuthToken)
    }

    @Test func returnsNoneForBenignStatus() {
        let issue = GatewayConnectionIssue.detect(from: "Connected")
        #expect(issue == .none)
    }
}
