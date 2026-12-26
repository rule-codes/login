#if Store
    internal import Cardinal
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL
    public import SQL_Interface
    import SQL_Macros

    extension Login.Passkey.Store.List: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> [Login.Passkey.Entry] {
            let account = asked.account.description
            return try Login.Passkey.Record.where { $0.account.eq(account) }
                .order { ($0.created.asc(), $0.id.asc()) }
                .limit(Int(clamping: asked.limit))
                .fetch.all(connection)
                .compactMap(\.entry)
        }
    }
#endif
