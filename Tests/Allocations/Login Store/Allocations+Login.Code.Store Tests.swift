#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import ISO_9075_Call_Level_Interface
    import Login_Store
    import SQL
    import Testing

    struct Empty: ISO.`9075`.Database {
        struct Dialect: ISO.`9075`.Dialect {
            func placeholder(_ offset: Int) -> String { "?" }
        }

        struct Connection: ISO.`9075`.Connection {
            var dialect: Dialect { Dialect() }

            func execute(_ statement: ISO.`9075`.Rendering) throws(ISO.`9075`.Error) -> Int { 0 }

            func fetchAll<Value>(
                _ statement: ISO.`9075`.Rendering,
                decode: (SQL.Row) throws(ISO.`9075`.Error) -> Value
            ) throws(ISO.`9075`.Error) -> [Value] { [] }
        }

        nonisolated(nonsending) func read<Value, Thrown: Swift.Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
            do throws(Thrown) { return try body(Connection()) } catch { throw .body(error) }
        }

        nonisolated(nonsending) func write<Value, Thrown: Swift.Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
            do throws(Thrown) { return try body(Connection()) } catch { throw .body(error) }
        }

        nonisolated(nonsending) func withRollback<Value, Thrown: Swift.Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
            do throws(Thrown) { return try body(Connection()) } catch { throw .body(error) }
        }
    }

    extension Allocations {
        @Test
        func `Login.Code.Store.Failure.init(_:) maps the error`() {
            Self.record("Login.Code.Store.Failure.init(_:)", expected: 0) {
                Benchmark.consume(Login.Code.Store.Failure(ISO.`9075`.Error.connection("")))
            }
        }

        // CEILING: the contexts of the three closures (issue, redeem, forget) that capture the database and the policy.
        @Test
        func `Login.Code.Store.init(database:policy:) keeps the database`() {
            let policy = Login.Code.Policy(alphabet: Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789"), length: 6, lifetime: .seconds(600))
            Self.record("Login.Code.Store.init(database:policy:)", expected: 3) {
                Benchmark.consume(Login.Code.Store(database: Empty(), policy: policy))
            }
        }

        // CEILING: the statement list and its query text.
        @Test
        func `Login.Code.Store.statements builds the statements`() {
            Self.record("Login.Code.Store.statements", expected: 2) {
                Benchmark.consume(Login.Code.Store.statements)
            }
        }
    }
#endif
