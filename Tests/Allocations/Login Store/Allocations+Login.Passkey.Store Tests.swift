#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import Login_Passkey
    import Login_Store
    import Testing

    extension Allocations {
        // CEILING: the statement list and the query text of each of its three statements.
        @Test
        func `Login.Passkey.Store.statements builds the statements`() {
            Self.record("Login.Passkey.Store.statements", expected: 4) {
                Benchmark.consume(Login.Passkey.Store.statements)
            }
        }
    }
#endif
