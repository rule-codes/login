#if Store
    public import ISO_9075_3
    public import Login
    public import SQL
    public import SQL_Interface
    internal import Time

    extension Login.Code.Store.Issue: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in policy: Login.Code.Policy) throws(ISO.`9075`.`3`.Error) -> Login.Code.Issue {
            let address = asked.address.address.lowercased()
            let digest = policy.digest(asked.code, for: asked.address)
            let existing = try Login.Code.Record.where { $0.address.eq(address) }.fetch.one(connection)
            var window = asked.moment
            var requests = 1
            var failures = 0
            if let existing {
                let since = max(asked.moment - existing.issued, .zero)
                if since < policy.gap { return .wait(policy.gap - since) }
                if let limit = policy.window, asked.moment - existing.window < limit.span {
                    guard existing.requests < Int(clamping: limit.requests) else { return .limited }
                    window = existing.window
                    requests = existing.requests + 1
                    failures = existing.failures
                }
            }
            let row = Login.Code.Record(
                address: address,
                digest: digest,
                issued: asked.moment,
                expires: asked.moment.advanced(clamping: policy.lifetime),
                attempts: 0,
                window: window,
                requests: requests,
                failures: failures
            )
            try Login.Code.Record.where { $0.address.eq(address) }.delete().execute(connection)
            try Login.Code.Record.insert { row }.execute(connection)
            return .issued
        }
    }
#endif
