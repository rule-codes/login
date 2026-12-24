#if Store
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
    struct `Login.Passkey.Store Tests` {
        static let make: Login.Passkey.Store.Laws.Make = { () throws(Login.Passkey.Store.Failure) in
            do {
                return try await Self.store()
            } catch {
                throw .unavailable
            }
        }

        static func store() async throws -> Login.Passkey.Store {
            let database = try SQLite.Database()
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
