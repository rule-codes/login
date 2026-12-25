#if Store
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface
    internal import Time

    extension Login.Session.Store.Copy: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Login.Session.Entry? {
            guard let row = try Login.Session.Record.live(asked.digest, at: asked.moment).fetch.one(connection) else { return nil }
            let copy = Login.Session.Record(
                digest: asked.session.digest,
                account: row.account,
                expires: row.expires,
                proofs: [Login.Proof](encoded: row.proofs).map(\.spending).encoded,
                failures: 0,
                browser: asked.browser.digest.hex,
                agent: asked.agent,
                started: asked.moment,
                used: asked.moment
            )
            try Login.Session.Record.insert { copy }.execute(connection)
            return copy.entry
        }
    }
#endif
