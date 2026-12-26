#if Passkey
    public import Email_Account
    public import Login
    import Product_Macro
    public import Time
    public import W3C_WebAuthn

    extension Login.Passkey {
        @Memberwise
        public struct Entry: Hashable, Sendable {
            public let id: [UInt8]
            public let account: Email.Account
            public let name: String
            public let created: Time.Instant
            public let used: Time.Instant?
            public let aaguid: W3C.WebAuthn.AAGUID
            public let transports: [W3C.WebAuthn.Transport]
            public let backup: Login.Passkey.Backup
            public let flagged: Bool
        }
    }

    extension Login.Passkey.Entry {
        public static var unnamed: String { "Passkey" }

        public static var length: Int { 60 }
    }
#endif
