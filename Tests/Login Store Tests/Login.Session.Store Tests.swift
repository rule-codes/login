#if Store
    import Email_Account
    import ISO_9075_3
    import Login
    import Login_Store
    import Login_Test_Support
    import SQL
    import SQL_Migrations
    import SQLite
    import SQLite_SQL
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite(.hang)
    struct `Login.Session.Store Tests` {
        static let make: Login.Session.Store.Laws.Make = { () throws(Login.Session.Store.Failure) in
            do {
                return try await Self.store()
            } catch {
                throw .unavailable
            }
        }

        static func store() async throws -> Login.Session.Store {
            try await store(over: SQLite.Database())
        }

        static func store(over database: SQLite.Database) async throws -> Login.Session.Store {
            var migrator = SQL.Migrator<SQLite.Database>()
            migrator.register("Login 1") { (connection: borrowing SQLite.Database.Connection) throws(ISO.`9075`.`3`.Error) in
                for statement in Login.Session.Store.statements {
                    _ = try connection.execute(statement.query)
                }
            }
            try await migrator.migrate(database)
            return Login.Session.Store(database: database)
        }

        @Test
        func `a session store that cannot reach its table says it is unavailable`() async throws {
            let store = Login.Session.Store(database: try SQLite.Database())
            await #expect(throws: Login.Session.Store.Failure.unavailable) {
                _ = try await store.list(try Email.Account("alice@example.com"), at: Time.Instant(secondsSinceUnixEpoch: 0), limit: 1)
            }
        }

        @Test
        func `a session opened at the first or the last second that time can state does not stop the store`() async throws {
            let store = try await Self.store()
            let account = try Email.Account("alice@example.com")
            var generator = SystemRandomNumberGenerator()
            let (first, last) = (Time.Instant(secondsSinceUnixEpoch: .min), Time.Instant(secondsSinceUnixEpoch: .max))
            let early = Login.Session(token: Secret(using: &generator))
            try await store.open(early, for: account, proofs: [], browser: Secret(using: &generator), agent: "agent", at: first)
            try await store.touch(early.digest, at: first)
            #expect(try await store.find(early, at: first)?.used == first)
            let late = Login.Session(token: Secret(using: &generator))
            try await store.open(late, for: account, proofs: [], browser: Secret(using: &generator), agent: "agent", at: last)
            #expect(try await store.find(late, at: last - .seconds(1))?.expiry == last)
        }

        @Test(arguments: [#"UPDATE "sessions" SET "browser" = '!'"#, #"UPDATE "sessions" SET "email" = 'nobody'"#] as [ISO.`9075`.`2`.Fragment])
        func `a stored session whose browser or account cannot be read is no session`(damage: ISO.`9075`.`2`.Fragment) async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            var generator = SystemRandomNumberGenerator()
            let session = Login.Session(token: Secret(using: &generator))
            let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            let account = try Email.Account("alice@example.com")
            try await store.open(session, for: account, proofs: [], browser: Secret(using: &generator), agent: "agent", at: start)
            #expect(try await store.find(session, at: start) != nil)
            let damaged = try await database.write { connection in try connection.execute(damage) }
            #expect(damaged == 1)
            #expect(try await store.find(session, at: start) == nil)
        }

        @Test
        func `opening a session clears the expired ones`() async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            var generator = SystemRandomNumberGenerator()
            let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            let account = try Email.Account("alice@example.com")
            for moment in [start, start + Login.Session.lifetime] {
                let session = Login.Session(token: Secret(using: &generator))
                try await store.open(session, for: account, proofs: [], browser: Secret(using: &generator), agent: "agent", at: moment)
            }
            let kept = try await database.write { connection in try connection.execute(#"UPDATE "sessions" SET "agent" = "agent""#) }
            #expect(kept == 1)
        }

        @Test
        func `the session store keeps the lifetime law`() async throws {
            #expect(try await Login.Session.Store.Laws.lifetime(Self.make))
        }

        @Test
        func `the session store keeps the touching law`() async throws {
            #expect(try await Login.Session.Store.Laws.touching(Self.make))
        }

        @Test
        func `the session store keeps the failures law`() async throws {
            #expect(try await Login.Session.Store.Laws.failures(Self.make))
        }

        @Test
        func `the session store keeps the proving law`() async throws {
            #expect(try await Login.Session.Store.Laws.proving(Self.make))
        }

        @Test
        func `the session store keeps the spending law: one proof of at most five minutes serves once`() async throws {
            #expect(try await Login.Session.Store.Laws.spending(Self.make))
        }

        @Test
        func `the session store keeps the overlapping law: a proof that is spent stays spent while another is written`() async throws {
            #expect(try await Login.Session.Store.Laws.overlapping(Self.make))
        }

        @Test
        func `the session store keeps the listing law`() async throws {
            #expect(try await Login.Session.Store.Laws.listing(Self.make))
        }

        @Test
        func `the session store keeps the closing law`() async throws {
            #expect(try await Login.Session.Store.Laws.closing(Self.make))
        }

        @Test
        func `the session store keeps the sweeping law`() async throws {
            #expect(try await Login.Session.Store.Laws.sweeping(Self.make))
        }

        @Test
        func `the session store keeps the ending law`() async throws {
            #expect(try await Login.Session.Store.Laws.ending(Self.make))
        }

        @Test
        func `the session store keeps the forgetting law`() async throws {
            #expect(try await Login.Session.Store.Laws.forgetting(Self.make))
        }

        @Test
        func `the session store keeps the copying law`() async throws {
            #expect(try await Login.Session.Store.Laws.copying(Self.make))
        }
    }
#endif
