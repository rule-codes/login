#if Store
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
    struct `Login.Code.Store Tests` {
        static let make: Login.Code.Store.Laws.Make = { policy throws(Login.Code.Store.Failure) in
            do {
                return try await Self.store(policy)
            } catch {
                throw .unavailable
            }
        }

        static func store(_ policy: Login.Code.Policy) async throws -> Login.Code.Store {
            let database = try SQLite.Database()
            var migrator = SQL.Migrator<SQLite.Database>()
            migrator.register("Login 1") { (connection: borrowing SQLite.Database.Connection) throws(ISO.`9075`.`3`.Error) in
                for statement in Login.Code.Store.statements {
                    _ = try connection.execute(statement.query)
                }
            }
            try await migrator.migrate(database)
            return Login.Code.Store(database: database, policy: policy)
        }

        @Test
        func `a code redeems once`() async throws {
            #expect(try await Login.Code.Store.Laws.once(Self.make))
        }

        @Test
        func `a wrong code spends an attempt`() async throws {
            #expect(try await Login.Code.Store.Laws.attempt(Self.make))
        }

        @Test
        func `an expired code is refused`() async throws {
            #expect(try await Login.Code.Store.Laws.expiry(Self.make))
        }

        @Test
        func `a second request within the gap waits`() async throws {
            #expect(try await Login.Code.Store.Laws.gap(Self.make))
        }

        @Test
        func `a later request replaces the code`() async throws {
            #expect(try await Login.Code.Store.Laws.replacement(Self.make))
        }

        @Test
        func `the window limits requests`() async throws {
            #expect(try await Login.Code.Store.Laws.window(Self.make))
        }

        @Test
        func `the window limits failures across codes`() async throws {
            #expect(try await Login.Code.Store.Laws.failures(Self.make))
        }

        @Test
        func `an address ignores case`() async throws {
            #expect(try await Login.Code.Store.Laws.caseless(Self.make))
        }

        @Test
        func `addresses are apart`() async throws {
            #expect(try await Login.Code.Store.Laws.apart(Self.make))
        }

        @Test
        func `a forgotten address keeps no code and no count`() async throws {
            #expect(try await Login.Code.Store.Laws.forgetting(Self.make))
        }

        @Test
        func `a request that seems to come before the last one waits the whole gap, however long`() async throws {
            let gap = Duration(attoseconds: .max)
            let policy = Login.Code.Policy(alphabet: .digits, length: 6, lifetime: .seconds(600), gap: gap)
            let store = try await Self.store(policy)
            let address = try Email.Address("ada@example.org")
            let code = try #require(policy.code("111111"))
            let moment = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            #expect(try await store.issue(code, to: address, at: moment) == .issued)
            #expect(try await store.issue(code, to: address, at: moment - .seconds(10)) == .wait(gap))
        }

        @Test
        func `a code whose lifetime is no whole number of nanoseconds can be issued and redeemed`() async throws {
            let policy = Login.Code.Policy(alphabet: .digits, length: 6, lifetime: .seconds(600) + Duration(attoseconds: 1))
            let store = try await Self.store(policy)
            let address = try Email.Address("ada@example.org")
            let code = try #require(policy.code("111111"))
            let moment = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            #expect(try await store.issue(code, to: address, at: moment) == .issued)
            #expect(try await store.redeem(code, for: address, at: moment + .seconds(599)) == .redeemed)
        }

        @Test
        func `a database without the code table is reported as unavailable`() async throws {
            let policy = Login.Code.Policy(alphabet: .digits, length: 6, lifetime: .seconds(600))
            let store = Login.Code.Store(database: try SQLite.Database(), policy: policy)
            let address = try Email.Address("ada@example.org")
            await #expect(throws: Login.Code.Store.Failure.unavailable) {
                try await store.forget(address)
            }
            let code = try #require(policy.code("111111"))
            let moment = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            await #expect(throws: Login.Code.Store.Failure.unavailable) {
                try await store.issue(code, to: address, at: moment)
            }
            await #expect(throws: Login.Code.Store.Failure.unavailable) {
                try await store.redeem(code, for: address, at: moment)
            }
        }
    }
#endif
