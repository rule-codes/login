public import Cardinal

extension Login.Code.Policy {
    public struct Window: Hashable, Sendable {
        public let span: Duration
        public let requests: Cardinal
        public let failures: Cardinal

        public init(span: Duration, requests: Cardinal, failures: Cardinal) {
            self.span = span
            self.requests = requests
            self.failures = failures
        }
    }
}
