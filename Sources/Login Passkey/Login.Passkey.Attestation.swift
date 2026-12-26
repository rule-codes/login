#if Passkey
    public import Login
    public import W3C_WebAuthn

    extension Login.Passkey {
        public struct Attestation: Hashable, Sendable {
            public let client: [UInt8]
            public let object: [UInt8]
            public let transports: [W3C.WebAuthn.Transport]
            public let name: String

            public init(
                client: [UInt8],
                object: [UInt8],
                transports: [W3C.WebAuthn.Transport],
                name: String
            ) {
                self.client = client
                self.object = object
                self.transports = transports
                self.name = name
            }
        }
    }
#endif
