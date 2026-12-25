#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import Login_Store
    import Testing

    extension Allocations {
        // CEILING: the statement list and the query text of each of its two statements.
        @Test
        func `Login.Session.Store.statements builds the statements`() {
            Self.record("Login.Session.Store.statements", expected: 3) {
                Benchmark.consume(Login.Session.Store.statements)
            }
        }
    }
#endif
