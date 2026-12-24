#if Store
    internal import Cardinal
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface

    extension Login.Session.Store.Sweep: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Cardinal {
            let (account, kept) = (asked.account.description, asked.current.hex)
            return try Login.Session.Record.where { $0.account.eq(account) && $0.digest.neq(kept) }.delete().changed(connection)
        }
    }
#endif
