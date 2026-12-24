#if Store
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface

    extension Login.Session.Store.Close: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Login.Session.Entry? {
            guard asked.digest != asked.current else { return nil }
            return try Login.Session.Record.owned(asked.digest.hex, by: asked.account.description)
                .delete()
                .returning(\.self)
                .fetch.one(connection)?
                .entry
        }
    }
#endif
