#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Key_Uri_Format
    import IETF_RFC_6238
    import Login
    import Login_Authenticator
    import Testing
    import Time

    struct Counted: RandomNumberGenerator {
        var state: UInt64 = 7

        mutating func next() -> UInt64 {
            state &+= 0x9e37_79b9_7f4a_7c15
            var z = state
            z = (z ^ (z >> 30)) &* 0xbf58_476d_1ce4_e5b9
            z = (z ^ (z >> 27)) &* 0x94d0_49bb_1331_11eb
            return z ^ (z >> 31)
        }
    }

    extension Allocations {
        static var instant: Time.Instant { Time.Instant(secondsSinceUnixEpoch: 1000) }

        @Test
        func `Login.Authenticator.App.enroll(using:) draws a secret`() {
            var generator = Counted()
            Self.record("Login.Authenticator.App.enroll(using:)", expected: 3) {
                do throws(IETF.RFC.`6238`.Error) {
                    Benchmark.consume(try Login.Authenticator.App.enroll(using: &generator))
                } catch {}
            }
        }

        @Test
        func `Login.Authenticator.App.verify(_:at:after:) validates a code`() throws {
            var generator = Counted()
            let app = try Login.Authenticator.App.enroll(using: &generator)
            Self.record("Login.Authenticator.App.verify(_:at:after:)", expected: 12) {
                Benchmark.consume(app.verify("123456", at: Self.instant, after: nil))
            }
        }

        @Test
        func `Login.Authenticator.App.key(issuer:account:) builds a key`() throws {
            var generator = Counted()
            let app = try Login.Authenticator.App.enroll(using: &generator)
            Self.record("Login.Authenticator.App.key(issuer:account:)", expected: 0) {
                do throws(Google.KeyUriFormat.Error) {
                    Benchmark.consume(try app.key(issuer: "example", account: "a@example.com"))
                } catch {}
            }
        }

        // CEILING: the TOTP generator keeps its secret in a new array.
        @Test
        func `Login.Authenticator.App.init(secret:) keeps the secret`() throws {
            var generator = Counted()
            let secret = try Login.Authenticator.App.enroll(using: &generator).secret
            Self.record("Login.Authenticator.App.init(secret:)", expected: 1) {
                do throws(IETF.RFC.`6238`.Error) {
                    Benchmark.consume(try Login.Authenticator.App(secret: secret))
                } catch {}
            }
        }
    }
#endif
