#if Passkey
    internal import Byte_Test_Support
    public import Login
    public import Login_Passkey

    extension Login.Passkey.Store {
        public enum Laws {}
    }

    extension Login.Passkey.Store.Laws {
        public typealias Make = @Sendable () async throws(Login.Passkey.Store.Failure) -> Login.Passkey.Store

        static let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)

        static var party: W3C.WebAuthn.RelyingParty {
            W3C.WebAuthn.RelyingParty(id: "example.org", name: "Example", origins: ["https://example.org"], userVerification: .preferred)
        }

        static func after(_ delay: Duration) -> Time.Instant { start.advanced(clamping: delay) }

        static func account(_ text: String) throws(Login.Passkey.Store.Failure) -> Email.Account {
            do {
                return try Email.Account(text)
            } catch {
                throw .unavailable
            }
        }

        static func secret() -> Secret {
            var generator = SystemRandomNumberGenerator()
            return Secret(using: &generator)
        }

        static func secret(_ encoded: String) throws(Login.Passkey.Store.Failure) -> Secret {
            guard let secret = Secret(encoded: encoded) else { throw .unavailable }
            return secret
        }

        static func register(
            _ store: Login.Passkey.Store,
            for name: String,
            challenged: String? = nil,
            given: String = "Laptop",
            client: [UInt8] = Example.registrationClient,
            object: [UInt8] = Example.attestationObject,
            at moment: Time.Instant
        ) async throws(Login.Passkey.Store.Failure) -> Login.Passkey.Entry? {
            try await store.challenge(secret(Example.registrationChallenge), for: account(challenged ?? name), browser: nil, at: start)
            return try await store.register(
                Login.Passkey.Attestation(
                    client: client,
                    object: object,
                    transports: [.internal],
                    name: given
                ),
                for: account(name),
                relyingParty: party,
                names: [:],
                at: moment
            )
        }

        static func assertion(
            client: [UInt8] = Example.authenticationClient,
            signature: [Byte] = Example.signature,
            user: [UInt8]? = nil
        ) -> Login.Passkey.Assertion {
            Login.Passkey.Assertion(
                credential: Example.credential,
                client: client,
                authenticator: Example.authenticatorData,
                signature: signature,
                user: user
            )
        }

        static func verify(
            _ store: Login.Passkey.Store,
            for name: String,
            browser: Secret,
            answering: Secret,
            handle: [UInt8]? = nil,
            presenting assertion: Login.Passkey.Assertion = assertion(),
            at moment: Time.Instant = after(.seconds(1))
        ) async throws(Login.Passkey.Store.Failure) -> Bool {
            try await store.challenge(secret(Example.authenticationChallenge), for: nil, browser: browser, at: start)
            return try await store.verify(
                assertion,
                for: account(name),
                handle: handle,
                browser: answering,
                relyingParty: party,
                at: moment
            )
        }

        public static func registration(_ make: Make) async throws(Login.Passkey.Store.Failure) -> Bool {
            let store = try await make()
            let alice = try account("alice@example.com")
            let entry = try await register(store, for: "alice@example.com", at: start)
            let listed = try await store.list(alice, limit: 10)
            let owner = try await store.owner(Example.credential)
            let again = try await register(store, for: "bob@example.com", at: start)
            return entry?.name == "Laptop" && entry?.id == Example.credential && listed == [entry].compactMap(\.self)
                && owner == alice && again == nil
        }

        public static func refusal(_ make: Make) async throws(Login.Passkey.Store.Failure) -> Bool {
            let store = try await make()
            let foreign = try await register(store, for: "alice@example.com", challenged: "bob@example.com", at: start)
            let late = try await register(store, for: "alice@example.com", at: after(Login.Passkey.Challenge.lifetime))
            let unattested = try await register(store, for: "alice@example.com", object: [], at: start)
            let unread = try await register(store, for: "alice@example.com", client: [], at: start)
            let listed = try await store.list(account("alice@example.com"), limit: 10)
            return foreign == nil && late == nil && unread == nil && unattested == nil && listed.isEmpty
        }

        public static func signing(_ make: Make) async throws(Login.Passkey.Store.Failure) -> Bool {
            let store = try await make()
            _ = try await register(store, for: "alice@example.com", at: start)
            let browser = secret()
            let elsewhere = try await verify(store, for: "alice@example.com", browser: browser, answering: secret())
            let stranger = try await verify(store, for: "bob@example.com", browser: browser, answering: browser)
            let mismatched = try await verify(store, for: "alice@example.com", browser: browser, answering: browser, handle: [1], presenting: assertion(user: [2]))
            let forged = try await verify(store, for: "alice@example.com", browser: browser, answering: browser, presenting: assertion(signature: []))
            let late = try await verify(store, for: "alice@example.com", browser: browser, answering: browser, at: after(Login.Passkey.Challenge.lifetime))
            let signed = try await verify(store, for: "alice@example.com", browser: browser, answering: browser)
            let replayed = try await store.verify(
                assertion(),
                for: account("alice@example.com"),
                handle: nil,
                browser: browser,
                relyingParty: party,
                at: after(.seconds(1))
            )
            let unread = try await verify(store, for: "alice@example.com", browser: browser, answering: browser, presenting: assertion(client: []))
            let used = try await store.find(Example.credential, for: account("alice@example.com"))?.used
            return !elsewhere && !stranger && !mismatched && !unread && !forged && !late && signed && !replayed && used == after(.seconds(1))
        }

        public static func renaming(_ make: Make) async throws(Login.Passkey.Store.Failure) -> Bool {
            let store = try await make()
            _ = try await register(store, for: "alice@example.com", given: "", at: start)
            let alice = try account("alice@example.com")
            let unnamed = try await store.find(Example.credential, for: alice)?.name
            let empty = try await store.rename(Example.credential, for: alice, to: "")
            let foreign = try await store.rename(Example.credential, for: account("bob@example.com"), to: "Theirs")
            let long = try await store.rename(Example.credential, for: alice, to: String(repeating: "a", count: 90))
            let name = try await store.find(Example.credential, for: alice)?.name
            return unnamed == "Passkey" && !empty && !foreign && long
                && name == String(repeating: "a", count: Login.Passkey.Entry.length)
        }

        public static func removal(_ make: Make) async throws(Login.Passkey.Store.Failure) -> Bool {
            let store = try await make()
            _ = try await register(store, for: "alice@example.com", at: start)
            let alice = try account("alice@example.com")
            let foreign = try await store.remove(Example.credential, for: account("bob@example.com"))
            let removed = try await store.remove(Example.credential, for: alice)
            let listed = try await store.list(alice, limit: 10)
            return foreign == nil && removed?.name == "Laptop" && listed.isEmpty
        }

        public static func forgetting(_ make: Make) async throws(Login.Passkey.Store.Failure) -> Bool {
            let store = try await make()
            _ = try await register(store, for: "alice@example.com", at: start)
            try await store.forget(account("alice@example.com"))
            return try await store.owner(Example.credential) == nil
        }
    }
#endif
