#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Email
    import NIST_FIPS_180_4
    import Google_Key_Uri_Format
    import IETF_RFC_3986
    import IETF_RFC_6238
    import IETF_RFC_6749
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
            Login.Code.Policy(alphabet: Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789"), length: 6, lifetime: .seconds(600))
        }

        static var digest: NIST.FIPS.`180`.`4`.Digest {
            var generator = Counted()
            return Secret(using: &generator).digest
        }

        static var proof: Login.Proof { Login.Proof(.passkey, at: instant) }

        static var uri: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://example.com/a") }

        static var endpoint: Login.Provider.Endpoint {
            Login.Provider.Endpoint(authorization: uri, token: uri, profile: uri)
        }

        static func provider() throws -> Login.Provider {
            Login.Provider(
                name: "example",
                endpoint: endpoint,
                scope: try IETF.RFC.`6749`.Scope("read"),
                credentials: .body,
                pkce: .required
            )
        }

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
        func `Login.Authenticator.App.enroll(using:) draws a secret`() {
            var generator = Counted()
            Self.record("Login.Authenticator.App.enroll(using:)", expected: 3) {
                Benchmark.consume(Login.Authenticator.App.enroll(using: &generator))
            }
        }

        @Test
        func `Login.Authenticator.App.verify(_:at:after:) validates a code`() {
            var generator = Counted()
            let app = Login.Authenticator.App.enroll(using: &generator)
            Self.record("Login.Authenticator.App.verify(_:at:after:)", expected: 12) {
                Benchmark.consume(app.verify("123456", at: Self.instant, after: nil))
            }
        }

        @Test
        func `Login.Authenticator.App.key(issuer:account:) builds a key`() {
            var generator = Counted()
            let app = Login.Authenticator.App.enroll(using: &generator)
            Self.record("Login.Authenticator.App.key(issuer:account:)", expected: 0) {
                do throws(Google.KeyUriFormat.Error) {
                    Benchmark.consume(try app.key(issuer: "example", account: "a@example.com"))
                } catch {}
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
                Benchmark.consume(policy.code("ABC-234"))
            }
        }

        @Test
        func `Login.Code.Policy.digest(_:for:) hashes the address and code`() throws {
            let policy = Self.policy
            let code = try #require(policy.code("ABC234"))
            let address = try Email.Address("a@example.com")
            Self.record("Login.Code.Policy.digest(_:for:)", expected: 3) {
                Benchmark.consume(policy.digest(code, for: address))
            }
        }

        @Test
        func `Login.Code.Policy.init(alphabet:length:lifetime:gap:attempts:window:) keeps its alphabet`() {
            let alphabet = Array("0123456789")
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

        @Test
        func `Login.Provider.Endpoint.init(authorization:token:profile:) keeps its addresses`() {
            let uri = Self.uri
            Self.record("Login.Provider.Endpoint.init(authorization:token:profile:)", expected: 0) {
                Benchmark.consume(Login.Provider.Endpoint(authorization: uri, token: uri, profile: uri))
            }
        }

        @Test
        func `Login.Provider.init(name:endpoint:scope:credentials:pkce:) keeps its fields`() throws {
            let endpoint = Self.endpoint
            let scope = try IETF.RFC.`6749`.Scope("read")
            Self.record("Login.Provider.init(name:endpoint:scope:credentials:pkce:)", expected: 0) {
                Benchmark.consume(Login.Provider(name: "example", endpoint: endpoint, scope: scope, credentials: .body, pkce: .required))
            }
        }

        @Test
        func `Login.Provider.authorization(client:redirect:state:scope:extensions:) builds a request`() throws {
            let provider = try Self.provider()
            let client = try IETF.RFC.`6749`.Client.Identifier("client")
            let state = try IETF.RFC.`6749`.State("state")
            let uri = Self.uri
            Self.record("Login.Provider.authorization(client:redirect:state:scope:extensions:)", expected: 0) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try provider.authorization(client: client, redirect: uri, state: state))
                } catch {}
            }
        }

        @Test
        func `Login.Provider.uri(_:) builds the address`() throws {
            let provider = try Self.provider()
            let request = try provider.authorization(
                client: IETF.RFC.`6749`.Client.Identifier("client"),
                redirect: Self.uri,
                state: IETF.RFC.`6749`.State("state")
            )
            Self.record("Login.Provider.uri(_:)", expected: 37) {
                Benchmark.consume(provider.uri(request))
            }
        }

        @Test
        func `Login.Provider.token(code:redirect:client:extensions:) builds an exchange`() throws {
            let provider = try Self.provider()
            let code = try IETF.RFC.`6749`.Authorization.Code("code")
            let client = IETF.RFC.`6749`.Client.Password(
                identifier: try IETF.RFC.`6749`.Client.Identifier("client"),
                secret: try IETF.RFC.`6749`.Client.Secret("secret")
            )
            let uri = Self.uri
            Self.record("Login.Provider.token(code:redirect:client:extensions:)", expected: 2) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try provider.token(code: code, redirect: uri, client: client))
                } catch {}
            }
        }

        @Test
        func `Login.Provider.Exchange.init(endpoint:request:basic:) keeps its fields`() throws {
            let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc")
            let uri = Self.uri
            Self.record("Login.Provider.Exchange.init(endpoint:request:basic:)", expected: 0) {
                Benchmark.consume(Login.Provider.Exchange(endpoint: uri, request: request, basic: nil))
            }
        }

        @Test
        func `Login.Provider.Exchange.body writes the form`() throws {
            let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc")
            let exchange = Login.Provider.Exchange(endpoint: Self.uri, request: request, basic: nil)
            Self.record("Login.Provider.Exchange.body", expected: 3) {
                Benchmark.consume(exchange.body)
            }
        }

        @Test
        func `Login.Provider.Exchange.authorization writes the header`() throws {
            let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc")
            let exchange = Login.Provider.Exchange(endpoint: Self.uri, request: request, basic: nil)
            Self.record("Login.Provider.Exchange.authorization", expected: 0) {
                Benchmark.consume(exchange.authorization)
            }
        }

        // CEILING: the TOTP generator keeps its secret in a new array.
        @Test
        func `Login.Authenticator.App.init(secret:) keeps the secret`() {
            var generator = Counted()
            let secret = Login.Authenticator.App.enroll(using: &generator).secret
            Self.record("Login.Authenticator.App.init(secret:)", expected: 1) {
                do throws(IETF.RFC.`6238`.Error) {
                    Benchmark.consume(try Login.Authenticator.App(secret: secret))
                } catch {}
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
