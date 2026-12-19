#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import ISO_9075_Call_Level_Interface
    import Login_Store
    import Testing

    extension Allocations {
        @Test
        func `Login.Code.Store.Failure.init(_:) maps the error`() {
            Self.record("Login.Code.Store.Failure.init(_:)", expected: 0) {
                Benchmark.consume(Login.Code.Store.Failure(ISO.`9075`.Error.connection("")))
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
