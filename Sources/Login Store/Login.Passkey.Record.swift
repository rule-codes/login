#if Store
    internal import Byte
    internal import Email_Account
    internal import IETF_RFC_4648
    internal import Login
    internal import Login_Passkey
    internal import SQL
    import SQL_Macros
    internal import Time
    internal import W3C_WebAuthn

    extension Login.Passkey {
        @Table("passkeys")
        struct Record: SQL::SQL.Table, Equatable, Sendable {
            let id: String
            @Column("email") let account: String
            @Column("publicKey") let key: String
            @Column("signCount") let counter: Int
            let aaguid: String
            @Column("backupEligible") let eligible: Bool
            @Column("backedUp") let synced: Bool
            let attestation: String
            let transports: String
            let name: String
            @Column(as: Login.Seconds.self) let created: Time.Instant
            @Column(as: Login.Seconds?.self) let used: Time.Instant?
            let flagged: Bool
        }
    }

    extension Login.Passkey.Record {
        static func text(_ credential: [UInt8]) -> String {
            [Byte](bitPatterns: credential).base64URL(padding: .omitted)
        }

        static func identified(_ id: String) -> SQL.Where<Self> {
            Self.where { $0.id.eq(id) }
        }

        static func owned(_ id: String, by account: String) -> SQL.Where<Self> {
            Self.where { $0.id.eq(id) && $0.account.eq(account) }
        }

        var credentialID: [UInt8]? {
            [Byte](base64URLEncoded: id, strictness: .strict)?.map(\.underlying)
        }

        var entry: Login.Passkey.Entry? {
            guard let credentialID else { return nil }
            let holder: Email.Account
            do throws(Email.Account.Error) {
                holder = try Email.Account(account)
            } catch {
                return nil
            }
            return Login.Passkey.Entry(
                id: credentialID,
                account: holder,
                name: name,
                created: created,
                used: used,
                aaguid: W3C.WebAuthn.AAGUID(hex: aaguid) ?? .zero,
                transports: transports.split(separator: ",").map { W3C.WebAuthn.Transport(rawValue: String($0)) },
                backup: Login.Passkey.Backup(eligible: eligible, synced: synced),
                flagged: flagged
            )
        }
    }
#endif
