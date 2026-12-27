#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Email
    import NIST_FIPS_180
    import Login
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

        static var policy: Login.Code.Policy {
            Login.Code.Policy(alphabet: .digits, length: 6, lifetime: .seconds(600))
        }

        static var digest: NIST.FIPS.`180`.Digest {
            var generator = Counted()
            return Secret(using: &generator).digest
        }

        static var proof: Login.Proof { Login.Proof(.passkey, at: instant) }

        @Test
        func `Login.Proof.init(_:at:) keeps its factor`() {
            Self.record("Login.Proof.init(_:at:)", expected: 0) {
                Benchmark.consume(Login.Proof(.passkey, at: Self.instant))
            }
        }

        @Test
        func `Login.Grant.init(proofs:) keeps its array`() {
            let proofs = [Self.proof]
            Self.record("Login.Grant.init(proofs:)", expected: 0) {
                Benchmark.consume(Login.Grant(proofs: proofs))
            }
        }

        // CEILING: the grant that is left holds its proofs in a new array.
        @Test
        func `Login.Grant.spending(_:at:window:) copies its proofs once`() {
            let grant = Login.Grant(proofs: [Self.proof])
            Self.record("Login.Grant.spending(_:at:window:)", expected: 1) {
                Benchmark.consume(grant.spending(.passkey, at: Self.instant))
            }
        }

        @Test
        func `Login.Grant.isFresh(at:window:) reads its proofs`() {
            let grant = Login.Grant(proofs: [Self.proof])
            Self.record("Login.Grant.isFresh(at:window:)", expected: 0) {
                Benchmark.consume(grant.isFresh(at: Self.instant))
            }
        }

        @Test
        func `Login.Grant.record(_:) appends a proof`() {
            var grant = Login.Grant(proofs: [])
            let proof = Self.proof
            Self.record("Login.Grant.record(_:)", expected: 1) {
                grant.record(proof)
            }
        }

        @Test
        func `Login.Requirement.isSatisfied(by:) collects the factors`() {
            let proofs = [Self.proof]
            Self.record("Login.Requirement.isSatisfied(by:)", expected: 2) {
                Benchmark.consume(Login.Requirement.oneFactor.isSatisfied(by: proofs))
            }
        }

        @Test
        func `Login.Reauthentication.isMet(by:at:window:) reads the grant`() {
            let reauthentication = Login.Reauthentication(holding: [.passkey], passkey: .accepted)
            let grant = Login.Grant(proofs: [Self.proof])
            Self.record("Login.Reauthentication.isMet(by:at:window:)", expected: 0) {
                Benchmark.consume(reauthentication.isMet(by: grant, at: Self.instant))
            }
        }

        @Test
        func `Login.Pending.init(digest:binding:first:expiry:remaining:) keeps its fields`() {
            let digest = Self.digest
            let proof = Self.proof
            Self.record("Login.Pending.init(digest:binding:first:expiry:remaining:)", expected: 0) {
                Benchmark.consume(Login.Pending(digest: digest, binding: digest, first: proof, expiry: Self.instant, remaining: 5))
            }
        }

        @Test
        func `Login.Pending.begin(after:browser:using:) draws a secret`() {
            var generator = Counted()
            let browser = Secret(using: &generator)
            let proof = Self.proof
            Self.record("Login.Pending.begin(after:browser:using:)", expected: 1) {
                Benchmark.consume(Login.Pending.begin(after: proof, browser: browser, using: &generator))
            }
        }

        @Test
        func `Login.Pending.check(_:browser:at:) compares digests`() {
            var generator = Counted()
            let browser = Secret(using: &generator)
            let (secret, pending) = Login.Pending.begin(after: Self.proof, browser: browser, using: &generator)
            Self.record("Login.Pending.check(_:browser:at:)", expected: 0) {
                do throws(Login.Pending.Error) {
                    try pending.check(secret, browser: browser, at: Self.instant)
                } catch {}
            }
        }

        @Test
        func `Login.Pending.fail() lowers the count`() {
            var generator = Counted()
            var (_, pending) = Login.Pending.begin(after: Self.proof, browser: Secret(using: &generator), using: &generator)
            Self.record("Login.Pending.fail()", expected: 0) {
                pending.fail()
            }
        }

        @Test
        func `Login.Pending.complete(with:) makes a grant`() {
            var generator = Counted()
            let (_, pending) = Login.Pending.begin(after: Self.proof, browser: Secret(using: &generator), using: &generator)
            let second = Self.proof
            Self.record("Login.Pending.complete(with:)", expected: 1) {
                do throws(Login.Pending.Error) {
                    Benchmark.consume(try pending.complete(with: second))
                } catch {}
            }
        }

        @Test
        func `Login.Recovery.Codes.init(digests:) keeps its array`() {
            let digests = [Self.digest]
            Self.record("Login.Recovery.Codes.init(digests:)", expected: 0) {
                Benchmark.consume(Login.Recovery.Codes(digests: digests))
            }
        }

        @Test
        func `Login.Recovery.Codes.generate(using:) makes ten codes`() {
            var generator = Counted()
            Self.record("Login.Recovery.Codes.generate(using:)", expected: 116) {
                Benchmark.consume(Login.Recovery.Codes.generate(using: &generator))
            }
        }

        @Test
        func `Login.Recovery.Codes.redeem(_:) removes a digest`() {
            var generator = Counted()
            let (codes, stored) = Login.Recovery.Codes.generate(using: &generator)
            let code = codes[0]
            Self.record("Login.Recovery.Codes.redeem(_:)", expected: 4) {
                Benchmark.consume(stored.redeem(code))
            }
        }

        @Test
        func `Login.Recovery.Codes.remaining reads the count`() {
            let stored = Login.Recovery.Codes(digests: [Self.digest])
            Self.record("Login.Recovery.Codes.remaining", expected: 0) {
                Benchmark.consume(stored.remaining)
            }
        }

        @Test
        func `Login.Code.Policy.draw(using:) draws a code`() {
            var generator = Counted()
            let policy = Self.policy
            Self.record("Login.Code.Policy.draw(using:)", expected: 0) {
                Benchmark.consume(policy.draw(using: &generator))
            }
        }

        @Test
        func `Login.Code.Policy.code(_:) normalises its input`() {
            let policy = Self.policy
            Self.record("Login.Code.Policy.code(_:)", expected: 4) {
                Benchmark.consume(policy.code("123-456"))
            }
        }

        @Test
        func `Login.Code.Policy.digest(_:for:) hashes the address and code`() throws {
            let policy = Self.policy
            let code = try #require(policy.code("123456"))
            let address = try Email.Address("a@example.com")
            Self.record("Login.Code.Policy.digest(_:for:)", expected: 3) {
                Benchmark.consume(policy.digest(code, for: address))
            }
        }

        @Test
        func `Login.Code.Policy.init(alphabet:length:lifetime:gap:attempts:window:) keeps its alphabet`() {
            let alphabet = Login.Code.Alphabet.digits
            Self.record("Login.Code.Policy.init(alphabet:length:lifetime:gap:attempts:window:)", expected: 0) {
                Benchmark.consume(Login.Code.Policy(alphabet: alphabet, length: 6, lifetime: .seconds(60)))
            }
        }

        @Test
        func `Login.Code.Policy.Window.init(span:requests:failures:) keeps its fields`() {
            Self.record("Login.Code.Policy.Window.init(span:requests:failures:)", expected: 0) {
                Benchmark.consume(Login.Code.Policy.Window(span: .seconds(60), requests: 3, failures: 5))
            }
        }

        // CEILING: the default set of trusted factors is built on each call.
        @Test
        func `Login.Requirement.after(_:holding:passkey:trusting:) builds the default set`() {
            let held: Set<Login.Factor> = [.passkey]
            Self.record("Login.Requirement.after(_:holding:passkey:trusting:)", expected: 1) {
                Benchmark.consume(Login.Requirement.after(.emailCode, holding: held, passkey: .accepted))
            }
        }
    }
#endif
