#if Store
    internal import Login
    internal import NIST_FIPS_180_4
    internal import SQL
    import SQL_Macros
    internal import Time

    extension Login.Code {
        @Table("login_codes")
        struct Record: SQL::SQL.Table, Equatable, Sendable {
            let address: String
            let digest: NIST.FIPS.`180`.`4`.Digest
            let issued: Time.Instant
            let expires: Time.Instant
            let attempts: Int
            @Column("window_start") let window: Time.Instant
            let requests: Int
            let failures: Int
        }
    }
#endif
