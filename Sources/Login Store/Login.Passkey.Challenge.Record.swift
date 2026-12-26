#if Store
    internal import Byte
    internal import ISO_9075_3
    internal import Login
    internal import Login_Passkey
    internal import NIST_FIPS_180
    internal import SQL
    import SQL_Macros
    internal import Time

    extension Login.Passkey.Challenge {
        @Table("challenges")
        struct Record: SQL::SQL.Table, Equatable, Sendable {
            let digest: NIST.FIPS.`180`.Digest
            @Column("email") let account: String
            let binding: String
            @Column(as: Login.Seconds.self) let expires: Time.Instant
        }
    }

    extension Login.Passkey.Challenge.Record {
        static func take(_ bytes: [UInt8], _ connection: borrowing some SQL.Connection) throws(ISO.`9075`.`3`.Error) -> Self? {
            let digest = NIST.FIPS.`180`.SHA256.digest(bytes.map(Byte.init(bitPattern:)))
            return try Self.where { $0.digest.eq(digest) }.delete().returning(\.self).fetch.one(connection)
        }
    }
#endif
