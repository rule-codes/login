#if Store
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface
    import SQL_Macros
    internal import Time

    extension Login.Session.Store.Open: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) {
            let moment = asked.moment
            try Login.Session.Record.where { $0.expires.lte(#bind(moment, as: Login.Seconds.self)) }.delete().execute(connection)
            let row = Login.Session.Record(
                digest: asked.session.digest,
                account: asked.account.description,
                expires: moment.advanced(clamping: Login.Session.lifetime),
                proofs: asked.proofs.encoded,
                failures: 0,
                browser: asked.browser.digest.hex,
                agent: asked.agent,
                started: moment,
                used: moment
            )
            try Login.Session.Record.insert { row }.execute(connection)
        }
    }
#endif
