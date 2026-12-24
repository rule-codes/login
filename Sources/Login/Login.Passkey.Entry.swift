public import Email_Account
public import Time
public import W3C_WebAuthn

extension Login.Passkey {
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

        public init(
            id: [UInt8],
            account: Email.Account,
            name: String,
            created: Time.Instant,
            used: Time.Instant?,
            aaguid: W3C.WebAuthn.AAGUID,
            transports: [W3C.WebAuthn.Transport],
            backup: Login.Passkey.Backup,
            flagged: Bool
        ) {
            self.id = id
            self.account = account
            self.name = name
            self.created = created
            self.used = used
            self.aaguid = aaguid
            self.transports = transports
            self.backup = backup
            self.flagged = flagged
        }
    }
}

extension Login.Passkey.Entry {
    public static var unnamed: String { "Passkey" }

    public static var length: Int { 60 }
}
