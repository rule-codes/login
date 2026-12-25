#if Store
    internal import Cardinal
    internal import Email_Account
    internal import Login
    internal import NIST_FIPS_180
    internal import SQL
    import SQL_Macros
    internal import Time

    extension Login.Session {
        @Table("sessions")
        struct Record: SQL::SQL.Table, Equatable, Sendable {
            let digest: NIST.FIPS.`180`.Digest
            @Column("email") let account: String
            @Column(as: Login.Seconds.self) let expires: Time.Instant
            let proofs: String
            let failures: Int
            let browser: String
            let agent: String
            @Column(as: Login.Seconds.self) let started: Time.Instant
            @Column(as: Login.Seconds.self) let used: Time.Instant
        }
    }

    extension Login.Session.Record {
        static func of(_ digest: NIST.FIPS.`180`.Digest) -> SQL.Where<Self> {
            Self.where { $0.digest.eq(digest) }
        }

        static func owned(_ digest: NIST.FIPS.`180`.Digest, by account: String) -> SQL.Where<Self> {
            Self.where { $0.digest.eq(digest) && $0.account.eq(account) }
        }

        static func live(_ digest: NIST.FIPS.`180`.Digest, at moment: Time.Instant) -> SQL.Where<Self> {
            Self.where { $0.digest.eq(digest) && $0.expires.gt(#bind(moment, as: Login.Seconds.self)) }
        }

        var entry: Login.Session.Entry? {
            guard let browser = NIST.FIPS.`180`.Digest(hex: browser) else { return nil }
            let holder: Email.Account
            do throws(Email.Account.Error) {
                holder = try Email.Account(account)
            } catch {
                return nil
            }
            return Login.Session.Entry(
                digest: digest,
                account: holder,
                proofs: [Login.Proof](encoded: proofs),
                browser: browser,
                agent: agent,
                started: started,
                used: used,
                expiry: expires,
                failures: Cardinal(UInt(clamping: failures))
            )
        }
    }
#endif
