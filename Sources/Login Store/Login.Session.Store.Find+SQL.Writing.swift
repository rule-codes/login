#if Store
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface

    extension Login.Session.Store.Find: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Login.Session.Entry? {
            try Login.Session.Record.live(asked.session.digest.hex, at: asked.moment).fetch.one(connection)?.entry
        }
    }
#endif
