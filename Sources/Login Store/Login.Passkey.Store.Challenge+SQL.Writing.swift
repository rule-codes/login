#if Store
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface
    import SQL_Macros
    internal import Secret
    internal import Time

    extension Login.Passkey.Store.Challenge: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) {
            let moment = asked.moment
            try Login.Passkey.Challenge.Record.where { $0.expires.lte(#bind(moment, as: Login.Seconds.self)) }.delete().execute(connection)
            let row = Login.Passkey.Challenge.Record(
                digest: asked.secret.digest,
                account: asked.account?.description ?? "",
                binding: asked.browser?.digest.hex ?? "",
                expires: moment.advanced(clamping: Login.Passkey.Challenge.lifetime)
            )
            try Login.Passkey.Challenge.Record.insert { row }.execute(connection)
        }
    }
#endif
