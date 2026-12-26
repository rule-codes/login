#if Store
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL
    public import SQL_Interface

    extension Login.Passkey.Store.Owner: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Email.Account? {
            try Login.Passkey.Record.identified(Login.Passkey.Record.text(asked.credential)).fetch.one(connection)?.entry?.account
        }
    }
#endif
