#if Store
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface
    import SQL_Macros
    internal import Time

    extension Login.Session.Store.Touch: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) {
            let (digest, moment) = (asked.digest, asked.moment)
            let stale = moment.advanced(clamping: .zero - Login.Session.precision)
            try Login.Session.Record.where { $0.digest.eq(digest) && $0.used.lte(#bind(stale, as: Login.Seconds.self)) }
                .update { $0.used = #bind(moment, as: Login.Seconds.self) }
                .execute(connection)
        }
    }
#endif
