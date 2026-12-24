#if Store
    internal import Cardinal
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface

    extension Login.Session.Store.Fail: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Bool {
            let session = Login.Session.Record.of(asked.digest.hex)
            let failures = try session.update { $0.failures += 1 }.returning(\.failures).fetch.one(connection)
            guard let failures, failures < Int(clamping: Login.Session.attempts) else {
                try session.delete().execute(connection)
                return true
            }
            return false
        }
    }
#endif
