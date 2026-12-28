import Login
import Random
import Testing

#if Authenticator
    import Byte
    import Google_Key_Uri_Format
    import Login_Authenticator
#endif

#if Passkey
    import Email_Account
    import Login_Passkey
    import W3C_WebAuthn
#endif

#if Provider
    import IETF_RFC_3986
    import IETF_RFC_6749
    import Login_Provider
#endif

@Suite
struct `Login Tests` {
    static func at(_ seconds: Int64) -> Time.Instant {
        Time.Instant(secondsSinceUnixEpoch: seconds)
    }

    @Test
    func `a pending sign-in completes with a second factor from the same browser in time`() throws {
        var generator = Random.Splitmix64(seed: 2)
        let browser = Secret(using: &generator)
        let first = Login.Proof(.emailCode, at: Self.at(1000))
        let (token, pending) = Login.Pending.begin(after: first, browser: browser, using: &generator)
        #expect(pending.remaining == 5)
        #expect(pending.expiry == Self.at(1300))
        try pending.check(token, browser: browser, at: Self.at(1299))
        let grant = try pending.complete(with: Login.Proof(.authenticatorApp, at: Self.at(1010)))
        #expect(grant.proofs.map(\.factor) == [.emailCode, .authenticatorApp])
        #expect(Login.Requirement.secondFactor.isSatisfied(by: grant.proofs))
    }

    @Test
    func `a pending sign-in is refused when late, from another browser, with another token, or worn out`() {
        var generator = Random.Splitmix64(seed: 3)
        let browser = Secret(using: &generator)
        let other = Secret(using: &generator)
        let first = Login.Proof(.provider, at: Self.at(0))
        let (token, begun) = Login.Pending.begin(after: first, browser: browser, using: &generator)
        var pending = begun
        #expect(throws: Login.Pending.Error.expired) { try pending.check(token, browser: browser, at: Self.at(300)) }
        #expect(throws: Login.Pending.Error.binding) { try pending.check(token, browser: other, at: Self.at(1)) }
        #expect(throws: Login.Pending.Error.mismatch) { try pending.check(other, browser: browser, at: Self.at(1)) }
        for _ in 0..<5 { pending.fail() }
        #expect(pending.remaining == 0)
        #expect(throws: Login.Pending.Error.exhausted) { try pending.check(token, browser: browser, at: Self.at(1)) }
        pending.fail()
        #expect(pending.remaining == 0)
    }

    @Test
    func `encoded proofs read back and an item that is no proof is left out`() {
        let proofs = [Login.Proof(.emailCode, at: Self.at(1000)), Login.Proof(.authenticatorApp, at: Self.at(-5))]
        #expect([Login.Proof](encoded: proofs.encoded) == proofs)
        let spent = [Login.Proof(.passkey, at: Self.at(7), spent: true)]
        #expect(spent.encoded == "passkey@7:spent")
        #expect([Login.Proof](encoded: spent.encoded) == spent)
        #expect([Login.Proof](encoded: "") == [])
        #expect([Login.Proof](encoded: ",passkey@,unknown@1,passkey@x,passkey,passkey@7,") == [Login.Proof(.passkey, at: Self.at(7))])
    }

    @Test
    func `a first factor does not complete a pending sign-in`() {
        var generator = Random.Splitmix64(seed: 4)
        let browser = Secret(using: &generator)
        let (_, pending) = Login.Pending.begin(
            after: Login.Proof(.emailCode, at: Self.at(0)),
            browser: browser,
            using: &generator
        )
        #expect(throws: Login.Pending.Error.factor(.provider)) {
            try pending.complete(with: Login.Proof(.provider, at: Self.at(1)))
        }
    }

    @Test
    func `requirements`() {
        let email = Login.Proof(.emailCode, at: Self.at(0))
        let provider = Login.Proof(.provider, at: Self.at(0))
        let passkey = Login.Proof(.passkey, at: Self.at(0))
        let app = Login.Proof(.authenticatorApp, at: Self.at(0))
        let recovery = Login.Proof(.recoveryCode, at: Self.at(0))
        #expect(Login.Requirement.oneFactor.isSatisfied(by: [email]))
        #expect(!Login.Requirement.oneFactor.isSatisfied(by: []))
        #expect(!Login.Requirement.secondFactor.isSatisfied(by: [email]))
        #expect(!Login.Requirement.secondFactor.isSatisfied(by: [email, provider]))
        #expect(!Login.Requirement.secondFactor.isSatisfied(by: [app]))
        #expect(Login.Requirement.secondFactor.isSatisfied(by: [provider, recovery]))
        #expect(Login.Requirement.secondFactor.isSatisfied(by: [passkey]))
        #expect(Login.Requirement.passkey.isSatisfied(by: [passkey]))
        #expect(!Login.Requirement.passkey.isSatisfied(by: [email, app]))
        #expect(!Login.Requirement.passkey.isSatisfied(by: [provider, recovery]))
    }

    @Test
    func `a step-up is fresh for five minutes after a second factor`() {
        var grant = Login.Grant(proofs: [Login.Proof(.emailCode, at: Self.at(0))])
        #expect(!grant.isFresh(at: Self.at(10)))
        grant.record(Login.Proof(.passkey, at: Self.at(100)))
        #expect(grant.isFresh(at: Self.at(100)))
        #expect(grant.isFresh(at: Self.at(400)))
        #expect(!grant.isFresh(at: Self.at(401)))
        #expect(!grant.isFresh(at: Self.at(99)))
        #expect(grant.isFresh(at: Self.at(130), window: .seconds(30)))
    }

    @Test
    func `a fresh proof is spent once, and stays a proof of its sign-in`() throws {
        let grant = Login.Grant(proofs: [Login.Proof(.passkey, at: Self.at(0)), Login.Proof(.recoveryCode, at: Self.at(350))])
        #expect(grant.spending(.passkey, at: Self.at(301)) == nil)
        let spent = try #require(grant.spending(.passkey, at: Self.at(300)))
        #expect(spent.proofs.map(\.spent) == [true, false])
        #expect(spent.spending(.passkey, at: Self.at(300)) == nil)
        #expect(spent.isFresh(at: Self.at(300)))
    }

    #if Passkey
        @Test
        func `a passkey challenge is live for five minutes and matches only its own secret`() throws {
            var generator = Random.Splitmix64(seed: 5)
            let (secret, challenge) = Login.Passkey.Challenge.issue(at: Self.at(50), using: &generator)
            try challenge.check(secret, at: Self.at(349))
            #expect(throws: Login.Passkey.Challenge.Error.expired) { try challenge.check(secret, at: Self.at(350)) }
            #expect(throws: Login.Passkey.Challenge.Error.mismatch) { try challenge.check(Secret(using: &generator), at: Self.at(60)) }
            let last = Self.at(.max).advanced(clamping: .seconds(1))
            #expect(Login.Passkey.Challenge.issue(at: last, using: &generator).challenge.expiry == last)
        }

        @Test
        func `passkey creation options name the account and its challenge, and exclude the passkeys it holds`() throws {
            var generator = Random.Splitmix64(seed: 9)
            let challenge = Secret(using: &generator)
            let account = try Email.Account("alice@example.com")
            let held = Login.Passkey.Entry(
                id: [4, 5, 6],
                account: account,
                name: "Laptop",
                created: Self.at(0),
                used: nil,
                aaguid: try #require(W3C.WebAuthn.AAGUID(bytes: [UInt8](repeating: 0, count: 16))),
                transports: [.internal],
                backup: Login.Passkey.Backup(eligible: true, synced: true),
                flagged: false
            )
            let party = W3C.WebAuthn.RelyingParty(id: "example.org", name: "Example", origins: ["https://example.org"], userVerification: .preferred)
            let created = try Login.Passkey.creation(for: account, handle: [1, 2, 3], challenge: challenge, excluding: [held], relyingParty: party)
            let options = String(decoding: created, as: UTF8.self)
            #expect(options.contains(#""user":{"id":"AQID","name":"alice@example.com","displayName":"alice@example.com"}"#))
            #expect(options.contains("\"challenge\":\"\(challenge.encoded)\""))
            #expect(options.contains(#""excludeCredentials":[{"type":"public-key","id":"BAUG","transports":["internal"]}]"#))
            let requested = String(decoding: try Login.Passkey.request(challenge: challenge, relyingParty: party), as: UTF8.self)
            #expect(requested.contains("\"challenge\":\"\(challenge.encoded)\""))
            #expect(requested.contains(#""rpId":"example.org""#))
            #expect(throws: W3C.WebAuthn.CreationOptions.Error.userID) {
                try Login.Passkey.creation(for: account, handle: [], challenge: challenge, excluding: [], relyingParty: party)
            }
        }
    #endif

    @Test
    func `ten recovery codes, each usable once, typed loosely`() throws {
        var generator = Random.Splitmix64(seed: 6)
        let (codes, stored) = Login.Recovery.Codes.generate(using: &generator)
        #expect(codes.count == 10)
        #expect(Set(codes).count == 10)
        #expect(stored.remaining == 10)
        for code in codes {
            #expect(code.count == 19)
            #expect(code.split(separator: "-").map(\.count) == [4, 4, 4, 4])
            #expect(code.allSatisfy { "abcdefghijklmnopqrstuvwxyz234567-".contains($0) })
        }
        let typed = " " + String(codes[3].uppercased().map { $0 == "-" ? " " : $0 }) + " "
        let left = try #require(stored.redeem(typed))
        #expect(left.remaining == 9)
        #expect(left.redeem(codes[3]) == nil)
        #expect(left.redeem(codes[4])?.remaining == 8)
        #expect(stored.redeem("aaaa-aaaa-aaaa-aaaa") == nil)
    }

    @Test
    func `a recovery code is read with 0 as o and 1 as l`() {
        #expect(Login.Recovery.Codes.normalized("AB0C-1D2E") == "abocld2e")
    }

    #if Authenticator
        @Test
        func `the authenticator app accepts RFC 6238 codes once, one step either side`() throws {
            let app = try Login.Authenticator.App(secret: Array("12345678901234567890".utf8).map(Byte.init(bitPattern:)))
            #expect(app.verify("287082", at: Self.at(59), after: nil) == 1)
            #expect(app.verify("287 082", at: Self.at(59), after: nil) == 1)
            #expect(app.verify("287082", at: Self.at(59), after: 1) == nil)
            #expect(app.verify("287082", at: Self.at(89), after: 0) == 1)
            #expect(app.verify("287082", at: Self.at(120), after: nil) == nil)
            #expect(app.verify("000000", at: Self.at(59), after: nil) == nil)
            #expect(app.verify("287082", at: Self.at(-1), after: nil) == nil)
        }

        @Test
        func `the authenticator app's address is the Key Uri Format`() throws {
            let app = try Login.Authenticator.App(secret: Array("12345678901234567890".utf8).map(Byte.init(bitPattern:)))
            #expect(
                try app.key(issuer: "Example Co", account: "ada@example.org").text
                    == "otpauth://totp/Example%20Co:ada%40example.org?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"
                    + "&issuer=Example%20Co&algorithm=SHA1&digits=6&period=30"
            )
        }

        @Test
        func `enrolment makes a 20-byte secret`() throws {
            var generator = Random.Splitmix64(seed: 7)
            let app = try Login.Authenticator.App.enroll(using: &generator)
            #expect(app.secret.count == 20)
        }
    #endif

    @Test
    func `what a sign-in needs depends on its first factor, what the account holds and whether it chose passkeys only`() {
        let held: Set<Login.Factor> = [.passkey, .authenticatorApp, .recoveryCode]
        #expect(Login.Requirement.after(.emailCode, holding: held, passkey: .accepted) == .secondFactor)
        #expect(Login.Requirement.after(.provider, holding: held, passkey: .accepted) == .secondFactor)
        #expect(Login.Requirement.after(.provider, holding: held, passkey: .accepted, trusting: [.passkey, .provider]) == .oneFactor)
        #expect(Login.Requirement.after(.provider, holding: held, passkey: .required, trusting: [.passkey, .provider]) == .passkey)
        #expect(Login.Requirement.after(.emailCode, holding: [.authenticatorApp], passkey: .required) == .secondFactor)
        #expect(Login.Requirement.after(.emailCode, holding: [], passkey: .accepted) == .oneFactor)
        #expect(Login.Requirement.after(.passkey, holding: held, passkey: .accepted) == .oneFactor)
    }

    @Test
    func `a step-up takes the passkey, else the app, a recovery code always, and passkeys only takes the passkey alone`() {
        #expect(Login.Reauthentication(holding: [.passkey, .authenticatorApp, .recoveryCode], passkey: .accepted).ways == [.passkey, .recoveryCode])
        #expect(Login.Reauthentication(holding: [.authenticatorApp, .recoveryCode], passkey: .accepted).ways == [.authenticatorApp, .recoveryCode])
        #expect(Login.Reauthentication(holding: [.recoveryCode], passkey: .accepted).ways == [.recoveryCode])
        #expect(Login.Reauthentication(holding: [.passkey, .recoveryCode], passkey: .required).ways == [.passkey])
        #expect(Login.Reauthentication(holding: [], passkey: .accepted).ways.isEmpty)
    }

    @Test
    func `a step-up is met by one of its ways within the window, or by any fresh sign-in when it has none`() {
        let app = Login.Reauthentication(holding: [.passkey, .authenticatorApp], passkey: .accepted)
        #expect(!app.isMet(by: Login.Grant(proofs: [Login.Proof(.authenticatorApp, at: Self.at(1000))]), at: Self.at(1100)))
        #expect(app.isMet(by: Login.Grant(proofs: [Login.Proof(.passkey, at: Self.at(1000))]), at: Self.at(1300)))
        #expect(!app.isMet(by: Login.Grant(proofs: [Login.Proof(.passkey, at: Self.at(1000))]), at: Self.at(1301)))
        let none = Login.Reauthentication(holding: [], passkey: .accepted)
        #expect(none.isMet(by: Login.Grant(proofs: [Login.Proof(.emailCode, at: Self.at(1000))]), at: Self.at(1200)))
        #expect(!none.isMet(by: Login.Grant(proofs: [Login.Proof(.emailCode, at: Self.at(1000))]), at: Self.at(1400)))
    }

    @Test
    func `the second factors map to the authenticators of NIST SP 800-63B`() {
        #expect(Login.Factor.passkey.authenticator == .multiFactorCryptographic)
        #expect(Login.Factor.authenticatorApp.authenticator == .singleFactorOTP)
        #expect(Login.Factor.recoveryCode.authenticator == .lookUpSecret)
        #expect(Login.Factor.emailCode.authenticator == nil)
        #expect(Login.Factor.provider.authenticator == nil)
    }

    @Test
    func `a code is drawn from its policy's alphabet and read back loosely`() throws {
        let policy = Login.Code.Policy(alphabet: .letters, length: 6, lifetime: .seconds(600))
        var generator = Random.Splitmix64(seed: 8)
        let code = policy.draw(using: &generator)
        #expect(code.text.count == 6)
        #expect(code.text.allSatisfy { policy.alphabet.letters.contains($0) })
        #expect(policy.code(" " + code.text.lowercased() + " ") == code)
        #expect(policy.code("ABCDE") == nil)
        #expect(policy.code("ABCDE1") == nil)
    }

    @Test
    func `an alphabet has at least two different letters`() throws {
        #expect(Login.Code.Alphabet([]) == nil)
        #expect(Login.Code.Alphabet(["A"]) == nil)
        #expect(Login.Code.Alphabet(["A", "A"]) == nil)
        #expect(try #require(Login.Code.Alphabet(["A", "B"])).letters == ["A", "B"])
        #expect(String(Login.Code.Alphabet.digits.letters) == "0123456789")
        #expect(String(Login.Code.Alphabet.letters.letters) == "ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
    }

    @Test
    func `a policy whose codes have no letters accepts no code`() {
        let policy = Login.Code.Policy(alphabet: .digits, length: 0, lifetime: .seconds(600))
        #expect(policy.code("") == nil)
        #expect(policy.code(" - ") == nil)
    }

    @Test
    func `a sign-in begun at the last moment that time can state expires at that moment`() {
        var generator = Random.Splitmix64(seed: 10)
        let last = Self.at(.max).advanced(clamping: .seconds(1))
        let browser = Secret(using: &generator)
        let (_, pending) = Login.Pending.begin(after: Login.Proof(.emailCode, at: last), browser: browser, using: &generator)
        #expect(pending.expiry == last)
    }

    @Test
    func `a code's digest is bound to its address`() throws {
        let policy = Login.Code.Policy(alphabet: .digits, length: 6, lifetime: .seconds(900))
        let code = try #require(policy.code("123456"))
        let alice = try Email.Address("alice@example.com")
        #expect(policy.digest(code, for: alice) == policy.digest(code, for: try Email.Address("ALICE@example.com")))
        #expect(policy.digest(code, for: alice) != policy.digest(code, for: try Email.Address("bob@example.com")))
    }

    #if Provider
        static func provider(_ credentials: Login.Provider.Credentials) throws -> Login.Provider {
            Login.Provider(
                name: Login.Provider.Name("example"),
                endpoint: Login.Provider.Endpoint(
                    authorization: try IETF.RFC.`3986`.URI("https://example.com/authorize"),
                    token: try IETF.RFC.`3986`.URI("https://example.com/token"),
                    profile: try IETF.RFC.`3986`.URI("https://example.com/me")
                ),
                scope: try IETF.RFC.`6749`.Scope("profile"),
                credentials: credentials,
                pkce: .optional
            )
        }

        @Test
        func `a provider's authorization address asks for its own scope unless one is given`() throws {
            let provider = try Self.provider(.body)
            let client = try IETF.RFC.`6749`.Client.Identifier("app")
            let redirect = try IETF.RFC.`3986`.URI("https://app.example/back")
            let state = try IETF.RFC.`6749`.State("xyz")
            let asked = try provider.authorization(client: client, redirect: redirect, state: state)
            #expect(asked.scope == provider.scope)
            let text = provider.uri(asked).value
            #expect(text.hasPrefix("https://example.com/authorize?response_type=code&client_id=app&"))
            #expect(text.hasSuffix("&scope=profile&state=xyz"))
            let email = try IETF.RFC.`6749`.Scope("email")
            #expect(try provider.authorization(client: client, redirect: redirect, state: state, scope: email).scope == email)
        }

        @Test
        func `a token exchange sends the client's secret in the header or in the body, as the provider takes it`() throws {
            let client = IETF.RFC.`6749`.Client.Password(
                identifier: try IETF.RFC.`6749`.Client.Identifier("app"),
                secret: try IETF.RFC.`6749`.Client.Secret("s3cret")
            )
            let code = try IETF.RFC.`6749`.Authorization.Code("abc")
            let redirect = try IETF.RFC.`3986`.URI("https://app.example/back")

            let header = try Self.provider(.basic).token(code: code, redirect: redirect, client: client)
            #expect(header.endpoint.value == "https://example.com/token")
            #expect(header.authorization == "Basic YXBwOnMzY3JldA==")
            #expect(!header.body.contains("s3cret"))
            #expect(!header.body.contains("client_id"))

            let body = try Self.provider(.body).token(code: code, redirect: redirect, client: client)
            #expect(body.authorization == nil)
            #expect(body.body.contains("grant_type=authorization_code&code=abc"))
            #expect(body.body.hasSuffix("&client_id=app&client_secret=s3cret"))
            #expect(body.body.split(separator: "&").filter { $0.hasPrefix("client_id=") }.count == 1)
            #expect(Login.Provider.Exchange.accept == "application/json")
        }

        @Test
        func `a profile needs only its provider and subject`() {
            let profile = Login.Provider.Profile(provider: Login.Provider.Name("example"), subject: Login.Provider.Subject("42"))
            #expect(profile.subject.text == "42")
            #expect(profile.name == nil && profile.username == nil && profile.email == nil && profile.picture == nil)
        }
    #endif
}
