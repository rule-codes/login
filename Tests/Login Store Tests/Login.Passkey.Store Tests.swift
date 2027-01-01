#if Store
    import ISO_9075_3
    import Login
    import Login_Passkey
    import Login_Store
    import Login_Test_Support
    import SQL
    import SQL_Migrations
    import SQLite
    import SQLite_SQL
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite(.hang)
    struct `Login.Passkey.Store Tests` {
        static let make: Login.Passkey.Store.Laws.Make = { () throws(Login.Passkey.Store.Failure) in
            do {
                return try await Self.store()
            } catch {
                throw .unavailable
            }
        }

        static func store() async throws -> Login.Passkey.Store {
            try await store(over: SQLite.Database())
        }

        static func store(over database: SQLite.Database) async throws -> Login.Passkey.Store {
            var migrator = SQL.Migrator<SQLite.Database>()
            migrator.register("Login 1") { (connection: borrowing SQLite.Database.Connection) throws(ISO.`9075`.`3`.Error) in
                for statement in Login.Passkey.Store.statements {
                    _ = try connection.execute(statement.query)
                }
            }
            try await migrator.migrate(database)
            return Login.Passkey.Store(database: database)
        }

        @Test
        func `a credential id is stored as base64url without padding`() async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            #expect(try await Login.Passkey.Store.Laws.registration { () throws(Login.Passkey.Store.Failure) in store })
            let kept = try await database.write { connection in
                try connection.execute(#"UPDATE "passkeys" SET "name" = "name" WHERE "id" = '-R85HbTJsv3g6nAYnLo_tj9Xm6YSKzOtlP8-wzAIS-Q'"#)
            }
            #expect(kept == 1)
        }

        @Test
        func `a public key is stored in lowercase hexadecimal`() async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            #expect(try await Login.Passkey.Store.Laws.registration { () throws(Login.Passkey.Store.Failure) in store })
            let kept = try await database.write { connection in
                try connection.execute(#"UPDATE "passkeys" SET "name" = "name" WHERE "publicKey" = lower("publicKey") AND "publicKey" GLOB '*[a-f]*'"#)
            }
            #expect(kept == 1)
        }

        @Test
        func `a signature counter that falls back refuses the sign-in and flags the passkey`() async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            #expect(try await Login.Passkey.Store.Laws.registration { () throws(Login.Passkey.Store.Failure) in store })
            let counted = try await database.write { connection in
                try connection.execute(#"UPDATE "passkeys" SET "signCount" = 7"#)
            }
            #expect(counted == 1)
            #expect(!(try await Login.Passkey.Store.Laws.signing { () throws(Login.Passkey.Store.Failure) in store }))
            let flagged = try await database.write { connection in
                try connection.execute(#"UPDATE "passkeys" SET "name" = "name" WHERE "flagged""#)
            }
            #expect(flagged == 1)
        }

        @Test(arguments: [#"UPDATE "passkeys" SET "id" = '!'"#, #"UPDATE "passkeys" SET "email" = 'nobody'"#] as [ISO.`9075`.`2`.Fragment])
        func `a stored passkey whose id or account cannot be read is no passkey`(damage: ISO.`9075`.`2`.Fragment) async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            #expect(try await Login.Passkey.Store.Laws.registration { () throws(Login.Passkey.Store.Failure) in store })
            let alice = try Email.Account("alice@example.com")
            let credential = try #require(try await store.list(alice, limit: 1).first?.id)
            #expect(try await store.owner(credential) == alice)
            let damaged = try await database.write { connection in try connection.execute(damage) }
            #expect(damaged == 1)
            #expect(try await store.owner(credential) == nil)
            #expect(try await store.list(alice, limit: 1).isEmpty)
        }

        @Test
        func `a stored passkey whose authenticator model cannot be read has the model zero`() async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            #expect(try await Login.Passkey.Store.Laws.registration { () throws(Login.Passkey.Store.Failure) in store })
            let damaged = try await database.write { connection in try connection.execute(#"UPDATE "passkeys" SET "aaguid" = '!'"#) }
            #expect(damaged == 1)
            #expect(try await store.list(try Email.Account("alice@example.com"), limit: 1).first?.aaguid == .zero)
        }

        @Test
        func `a new challenge clears the expired ones, and a forgotten account keeps none`() async throws {
            let database = try SQLite.Database()
            let store = try await Self.store(over: database)
            let alice = try Email.Account("alice@example.com")
            var generator = SystemRandomNumberGenerator()
            let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)
            try await store.challenge(Secret(using: &generator), for: alice, browser: nil, at: start)
            try await store.challenge(Secret(using: &generator), for: alice, browser: nil, at: start + Login.Passkey.Challenge.lifetime)
            let kept = try await database.write { connection in try connection.execute(#"UPDATE "challenges" SET "binding" = "binding""#) }
            #expect(kept == 1)
            try await store.forget(alice)
            let left = try await database.write { connection in try connection.execute(#"UPDATE "challenges" SET "binding" = "binding""#) }
            #expect(left == 0)
        }

        @Test
        func `a passkey store that cannot reach its table says it is unavailable`() async throws {
            let store = Login.Passkey.Store(database: try SQLite.Database())
            await #expect(throws: Login.Passkey.Store.Failure.unavailable) {
                _ = try await store.owner([1])
            }
        }

        @Test
        func `the passkey store keeps the registration law`() async throws {
            #expect(try await Login.Passkey.Store.Laws.registration(Self.make))
        }

        @Test
        func `the passkey store keeps the refusal law`() async throws {
            #expect(try await Login.Passkey.Store.Laws.refusal(Self.make))
        }

        @Test
        func `the passkey store keeps the signing law`() async throws {
            #expect(try await Login.Passkey.Store.Laws.signing(Self.make))
        }

        @Test
        func `the passkey store keeps the renaming law`() async throws {
            #expect(try await Login.Passkey.Store.Laws.renaming(Self.make))
        }

        @Test
        func `the passkey store keeps the removal law`() async throws {
            #expect(try await Login.Passkey.Store.Laws.removal(Self.make))
        }

        @Test
        func `the passkey store keeps the forgetting law`() async throws {
            #expect(try await Login.Passkey.Store.Laws.forgetting(Self.make))
        }
    }
#endif
