#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import ISO_9075_3
    import Login_Store
    import SQL
    import Testing

    struct Empty: ISO.`9075`.`3`.Database {
        struct Dialect: ISO.`9075`.`2`.Dialect {
            func placeholder(_ position: Ordinal) -> String { "?" }
        }

        struct Connection: ISO.`9075`.`3`.Connection {
            var dialect: Dialect { Dialect() }

            func execute(_ statement: ISO.`9075`.`2`.Rendering) throws(ISO.`9075`.`3`.Error) -> Cardinal { .zero }

            func fetchAll<Value>(
                _ statement: ISO.`9075`.`2`.Rendering,
                decode: (SQL.Row) throws(ISO.`9075`.`3`.Error) -> Value
            ) throws(ISO.`9075`.`3`.Error) -> [Value] { [] }
        }

        nonisolated(nonsending) func read<Value, Thrown: Swift.Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
            do throws(Thrown) { return try body(Connection()) } catch { throw .body(error) }
        }

        nonisolated(nonsending) func write<Value, Thrown: Swift.Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
            do throws(Thrown) { return try body(Connection()) } catch { throw .body(error) }
        }

        nonisolated(nonsending) func withRollback<Value, Thrown: Swift.Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
            do throws(Thrown) { return try body(Connection()) } catch { throw .body(error) }
        }
    }

    extension Allocations {
        @Test
        func `Login.Code.Store.Failure.init(_:) maps the error`() {
            Self.record("Login.Code.Store.Failure.init(_:)", expected: 0) {
                Benchmark.consume(Login.Code.Store.Failure(ISO.`9075`.`3`.Error.connection("")))
            }
        }

        // CEILING: the context of the closure that gives the policy, and for each of the three operations (issue,
        // redeem, forget) the context of its function (database and that closure) and of its conversion into the store.
        @Test
        func `Login.Code.Store.init(database:policy:) keeps the database`() {
            let policy = Login.Code.Policy(alphabet: Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789"), length: 6, lifetime: .seconds(600))
            Self.record("Login.Code.Store.init(database:policy:)", expected: 7) {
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
