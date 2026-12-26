#if Store
    public import ISO_9075_3
    public import Login
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface
    internal import Time

    extension Login.Session.Store.Spend: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Bool {
            guard let held = try Login.Session.Record.live(asked.digest, at: asked.moment).held().fetch.one(connection)?.proofs,
                let grant = Login.Grant(proofs: [Login.Proof](encoded: held)).spending(asked.factor, at: asked.moment)
            else { return false }
            let proofs = grant.proofs.encoded
            let session = Login.Session.Record.of(asked.digest).where { $0.proofs.eq(held) }
            return try session.update { $0.proofs = proofs }.returning(\.digest).fetch.one(connection) != nil
        }
    }
#endif
