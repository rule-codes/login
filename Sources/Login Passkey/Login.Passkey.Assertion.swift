#if Passkey
    public import Byte
    public import Login
    import Product_Macro

    extension Login.Passkey {
        @Memberwise
        public struct Assertion: Hashable, Sendable {
            public let credential: [UInt8]
            public let client: [UInt8]
            public let authenticator: [UInt8]
            public let signature: [Byte]
            public let user: [UInt8]?
        }
    }
#endif
