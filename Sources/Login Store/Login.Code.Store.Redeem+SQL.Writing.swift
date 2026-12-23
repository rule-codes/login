#if Store
    public import ISO_9075_Call_Level_Interface
    public import Login
    public import SQL
    public import SQL_Interface
    internal import Time

    extension Login.Code.Store.Redeem: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in policy: Login.Code.Policy) throws(ISO.`9075`.Error) -> Login.Code.Redemption {
            let address = asked.address.address.lowercased()
            let digest = policy.digest(asked.code, for: asked.address)
            guard let row = try Login.Code.Record.where({ $0.address.eq(address) }).fetch.one(connection),
                asked.moment < row.expires
            else { return .refused }
            if let attempts = policy.attempts, row.attempts >= Int(clamping: attempts) { return .refused }
            if let limit = policy.window, asked.moment - row.window < limit.span, row.failures >= Int(clamping: limit.failures) {
                return .refused
            }
            guard row.digest == digest else {
                let (attempts, failures) = (row.attempts + 1, row.failures + 1)
                try Login.Code.Record.where { $0.address.eq(address) }
                    .update {
                        $0.attempts = attempts
                        $0.failures = failures
                    }
                    .execute(connection)
                return .refused
            }
            try Login.Code.Record.where { $0.address.eq(address) }.delete().execute(connection)
            return .redeemed
        }
    }
#endif
