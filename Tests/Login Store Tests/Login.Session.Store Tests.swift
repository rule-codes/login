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
    import Testing

    @Suite(.timeLimit(.minutes(1)))
    struct `Login.Session.Store Tests` {
        static let make: Login.Session.Store.Laws.Make = { () throws(Login.Session.Store.Failure) in
            do {
                return try await Self.store()
            } catch {
                throw .unavailable
            }
        }

        static func store() async throws -> Login.Session.Store {
            let database = try SQLite.Database()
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
