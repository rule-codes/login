#if Store
    internal import Cardinal
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import SQL
    public import SQL_Interface
    import SQL_Macros
    internal import Time

    extension Login.Session.Store.List: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> [Login.Session.Entry] {
            let (account, moment) = (asked.account.description, asked.moment)
            return try Login.Session.Record.where { $0.account.eq(account) && $0.expires.gt(#bind(moment, as: Login.Seconds.self)) }
                .order { ($0.used.desc(), $0.digest.asc()) }
                .limit(Int(clamping: asked.limit))
                .fetch.all(connection)
                .compactMap(\.entry)
        }
    }
#endif
