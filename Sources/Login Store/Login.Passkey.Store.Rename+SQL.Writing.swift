#if Store
    internal import Cardinal
    internal import Email_Account
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL
    public import SQL_Interface

    extension Login.Passkey.Store.Rename: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Bool {
            let kept = String(asked.name.prefix(Login.Passkey.Entry.length))
            guard !kept.isEmpty else { return false }
            let changed = try Login.Passkey.Record.owned(Login.Passkey.Record.text(asked.credential), by: asked.account.description)
                .update { $0.name = kept }
                .changed(connection)
            return changed > .zero
        }
    }
#endif
