extension Login.Passkey {
    public struct Assertion: Hashable, Sendable {
        public let credential: [UInt8]
        public let client: [UInt8]
        public let authenticator: [UInt8]
        public let signature: [UInt8]
        public let user: [UInt8]?

        public init(
            credential: [UInt8],
            client: [UInt8],
            authenticator: [UInt8],
            signature: [UInt8],
            user: [UInt8]?
        ) {
            self.credential = credential
            self.client = client
            self.authenticator = authenticator
            self.signature = signature
            self.user = user
        }
    }
}
