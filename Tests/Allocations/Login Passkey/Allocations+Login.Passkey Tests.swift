#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import Login_Passkey
    import NIST_FIPS_180
    import Secret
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

        static var digest: NIST.FIPS.`180`.Digest {
            var generator = Counted()
            return Secret(using: &generator).digest
        }

        @Test
        func `Login.Passkey.Challenge.init(digest:expiry:) keeps its digest`() {
            let digest = Self.digest
            Self.record("Login.Passkey.Challenge.init(digest:expiry:)", expected: 0) {
                Benchmark.consume(Login.Passkey.Challenge(digest: digest, expiry: Self.instant))
            }
        }

        @Test
        func `Login.Passkey.Challenge.check(_:at:) compares digests`() {
            var generator = Counted()
            let (secret, challenge) = Login.Passkey.Challenge.issue(at: Self.instant, using: &generator)
            Self.record("Login.Passkey.Challenge.check(_:at:)", expected: 0) {
                do throws(Login.Passkey.Challenge.Error) {
                    try challenge.check(secret, at: Self.instant)
                } catch {}
            }
        }

        @Test
        func `Login.Passkey.Challenge.issue(at:using:) draws a secret`() {
            var generator = Counted()
            Self.record("Login.Passkey.Challenge.issue(at:using:)", expected: 1) {
                Benchmark.consume(Login.Passkey.Challenge.issue(at: Self.instant, using: &generator))
            }
        }
    }
#endif
