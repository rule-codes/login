#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Login
    import Login_Passkey
    import NIST_FIPS_180
    import Random
    import Secret
    import Testing
    import Time

    extension Allocations {
        static var instant: Time.Instant { Time.Instant(secondsSinceUnixEpoch: 1000) }

        static var digest: NIST.FIPS.`180`.Digest {
            var generator = Random.Splitmix64(seed: 7)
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
            var generator = Random.Splitmix64(seed: 7)
            let (secret, challenge) = Login.Passkey.Challenge.issue(at: Self.instant, using: &generator)
            Self.record("Login.Passkey.Challenge.check(_:at:)", expected: 0) {
                do throws(Login.Passkey.Challenge.Error) {
                    try challenge.check(secret, at: Self.instant)
                } catch {}
            }
        }

        @Test
        func `Login.Passkey.Challenge.issue(at:using:) draws a secret`() {
            var generator = Random.Splitmix64(seed: 7)
            Self.record("Login.Passkey.Challenge.issue(at:using:)", expected: 1) {
                Benchmark.consume(Login.Passkey.Challenge.issue(at: Self.instant, using: &generator))
            }
        }
    }
#endif
