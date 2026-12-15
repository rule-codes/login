#if Store
    internal import FIPS_180_4
    public import ISO_9075_Call_Level_Interface
    public import Login
    public import SQL
    import SQL_Macros
    internal import Time

    extension Login.Code.Store {
        public init(database: some ISO.`9075`.Database, policy: Login.Code.Policy) {
            self.init(
                issue: { input throws(Failure) in
                    let address = input.address.address.lowercased()
                    let digest = policy.digest(input.code, for: input.address).hex
                    return try await database.write(as: Failure.self) { connection throws(ISO.`9075`.Error) in
                        let existing = try Login.Code.Record.where { $0.address.eq(address) }.fetch.one(connection)
                        var window = input.moment
                        var requests = 1
                        var failures = 0
                        if let existing {
                            let since = input.moment - existing.issued
                            if since < policy.gap { return .wait(policy.gap - since) }
                            if let limit = policy.window, input.moment - existing.window < limit.span {
                                guard existing.requests < Int(clamping: limit.requests) else { return .limited }
                                window = existing.window
                                requests = existing.requests + 1
                                failures = existing.failures
                            }
                        }
                        let row = Login.Code.Record(
                            address: address,
                            digest: digest,
                            issued: input.moment,
                            expires: input.moment + policy.lifetime,
                            attempts: 0,
                            window: window,
                            requests: requests,
                            failures: failures
                        )
                        try Login.Code.Record.where { $0.address.eq(address) }.delete().execute(connection)
                        try Login.Code.Record.insert { row }.execute(connection)
                        return .issued
                    }
                },
                redeem: { input throws(Failure) in
                    let address = input.address.address.lowercased()
                    let digest = policy.digest(input.code, for: input.address)
                    return try await database.write(as: Failure.self) { connection throws(ISO.`9075`.Error) in
                        guard let row = try Login.Code.Record.where({ $0.address.eq(address) }).fetch.one(connection),
                            input.moment < row.expires
                        else { return .refused }
                        if let attempts = policy.attempts, row.attempts >= Int(clamping: attempts) { return .refused }
                        if let limit = policy.window, input.moment - row.window < limit.span, row.failures >= Int(clamping: limit.failures) {
                            return .refused
                        }
                        guard NIST.FIPS.`180`.`4`.Digest(hex: row.digest) == digest else {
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
                },
                forget: { input throws(Failure) in
                    let address = input.address.address.lowercased()
                    try await database.write(as: Failure.self) { connection throws(ISO.`9075`.Error) in
                        try Login.Code.Record.where { $0.address.eq(address) }.delete().execute(connection)
                    }
                }
            )
        }
    }

    extension Login.Code.Store {
        public static var statements: [SQL.Expression<Void>] {
            [
                #sql(
                    """
                    CREATE TABLE "login_codes" (
                        "address" text NOT NULL PRIMARY KEY,
                        "digest" text NOT NULL,
                        "issued" timestamp without time zone NOT NULL,
                        "expires" timestamp without time zone NOT NULL,
                        "attempts" integer NOT NULL,
                        "window_start" timestamp without time zone NOT NULL,
                        "requests" integer NOT NULL,
                        "failures" integer NOT NULL
                    )
                    """,
                    as: Void.self
                )
            ]
        }
    }
#endif
