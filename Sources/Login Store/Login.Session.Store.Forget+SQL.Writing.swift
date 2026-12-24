#if Store
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import SQL
    public import SQL_Interface

    extension Login.Session.Store.Forget: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) {
            let account = asked.account.description
            try Login.Session.Record.where { $0.account.eq(account) }.delete().execute(connection)
        }
    }
#endif
