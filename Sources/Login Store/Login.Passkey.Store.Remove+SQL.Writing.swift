#if Store
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL
    public import SQL_Interface

    extension Login.Passkey.Store.Remove: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Login.Passkey.Entry? {
            try Login.Passkey.Record.owned(Login.Passkey.Record.text(asked.credential), by: asked.account.description)
                .delete()
                .returning(\.self)
                .fetch.one(connection)?
                .entry
        }
    }
#endif
