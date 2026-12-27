public import Login

extension Login.Session.Store {
    public enum Laws {}
}

extension Login.Session.Store.Laws {
    public typealias Make = @Sendable () async throws(Login.Session.Store.Failure) -> Login.Session.Store

    static let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)

    static func after(_ delay: Duration) -> Time.Instant { start.advanced(clamping: delay) }

    static func account(_ text: String) throws(Login.Session.Store.Failure) -> Email.Account {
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

    static func open(
        _ store: Login.Session.Store,
        for name: String,
        at moment: Time.Instant
    ) async throws(Login.Session.Store.Failure) -> Login.Session {
        let session = Login.Session(token: secret())
        try await store.open(
            session,
            for: account(name),
            proofs: [Login.Proof(.emailCode, at: moment)],
            browser: secret(),
            agent: "agent",
            at: moment
        )
        return session
    }

    public static func lifetime(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let alice = try account("alice@example.com")
        let session = try await open(store, for: "alice@example.com", at: start)
        let last = try await store.find(session, at: after(Login.Session.lifetime - .seconds(1)))
        let after = try await store.find(session, at: after(Login.Session.lifetime))
        return last?.account == alice && last?.proofs == [Login.Proof(.emailCode, at: start)] && after == nil
    }

    public static func touching(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let session = try await open(store, for: "alice@example.com", at: start)
        try await store.touch(session.digest, at: after(Login.Session.precision - .seconds(1)))
        let early = try await store.find(session, at: start)
        try await store.touch(session.digest, at: after(Login.Session.precision))
        let due = try await store.find(session, at: start)
        return early?.used == start && due?.used == after(Login.Session.precision)
    }

    public static func failures(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let session = try await open(store, for: "alice@example.com", at: start)
        var left = Login.Session.attempts.subtract.saturating(.one)
        while left > .zero {
            let ended = try await store.fail(session.digest)
            let held = try await store.find(session, at: start)
            guard !ended, held != nil else { return false }
            left = left.subtract.saturating(.one)
        }
        let ended = try await store.fail(session.digest)
        let held = try await store.find(session, at: start)
        return ended && held == nil
    }

    public static func proving(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let session = try await open(store, for: "alice@example.com", at: start)
        let proofs = [Login.Proof(.emailCode, at: start), Login.Proof(.passkey, at: after(.seconds(1)))]
        try await store.prove(session.digest, with: proofs[1])
        try await store.prove(Login.Session(token: secret()).digest, with: proofs[1])
        return try await store.find(session, at: start)?.proofs == proofs
    }

    public static func spending(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let session = try await open(store, for: "alice@example.com", at: start)
        let none = try await store.spend(session.digest, factor: .passkey, at: start)
        let proofs = [Login.Proof(.emailCode, at: start), Login.Proof(.passkey, at: start)]
        try await store.prove(session.digest, with: proofs[1])
        let late = try await store.spend(session.digest, factor: .passkey, at: after(Login.Grant.stepUp + .seconds(1)))
        let first = try await store.spend(session.digest, factor: .passkey, at: after(Login.Grant.stepUp))
        let second = try await store.spend(session.digest, factor: .passkey, at: after(Login.Grant.stepUp))
        let kept = try await store.find(session, at: start)?.proofs
        return !none && !late && first && !second && kept == [proofs[0], proofs[1].spending]
    }

    public static func overlapping(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        for round in 0..<20 {
            let session = try await open(store, for: "alice\(round)@example.com", at: start)
            let (first, second) = (Login.Proof(.passkey, at: start), Login.Proof(.passkey, at: after(.seconds(1))))
            try await store.prove(session.digest, with: first)
            async let spent = store.spend(session.digest, factor: .passkey, at: start)
            async let proven: Void = store.prove(session.digest, with: second)
            let served: Bool
            do {
                served = try await spent
                try await proven
            } catch {
                throw .unavailable
            }
            let held = try await store.find(session, at: start)?.proofs
            guard served, held == [Login.Proof(.emailCode, at: start), first.spending, second] else { return false }
        }
        return true
    }

    public static func listing(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let first = try await open(store, for: "alice@example.com", at: start)
        let second = try await open(store, for: "alice@example.com", at: after(.seconds(1)))
        _ = try await open(store, for: "bob@example.com", at: after(.seconds(2)))
        let all = try await store.list(account("alice@example.com"), at: after(.seconds(3)), limit: 10)
        let newest = try await store.list(account("alice@example.com"), at: after(.seconds(3)), limit: 1)
        return all.map(\.digest) == [second.digest, first.digest] && newest.map(\.digest) == [second.digest]
    }

    public static func closing(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let alice = try account("alice@example.com")
        let current = try await open(store, for: "alice@example.com", at: start)
        let other = try await open(store, for: "alice@example.com", at: start)
        let stranger = try await open(store, for: "bob@example.com", at: start)
        let own = try await store.close(current.digest, for: alice, keeping: current.digest)
        let foreign = try await store.close(stranger.digest, for: alice, keeping: current.digest)
        let closed = try await store.close(other.digest, for: alice, keeping: current.digest)
        let gone = try await store.find(other, at: start)
        let kept = try await store.find(stranger, at: start)
        return own == nil && foreign == nil && closed?.digest == other.digest && gone == nil && kept != nil
    }

    public static func sweeping(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let current = try await open(store, for: "alice@example.com", at: start)
        let other = try await open(store, for: "alice@example.com", at: start)
        let stranger = try await open(store, for: "bob@example.com", at: start)
        let count = try await store.sweep(account("alice@example.com"), keeping: current.digest)
        let gone = try await store.find(other, at: start)
        let kept = try await store.find(current, at: start)
        let theirs = try await store.find(stranger, at: start)
        return count == 1 && gone == nil && kept != nil && theirs != nil
    }

    public static func ending(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let session = try await open(store, for: "alice@example.com", at: start)
        let other = try await open(store, for: "alice@example.com", at: start)
        try await store.end(session.digest)
        let ended = try await store.find(session, at: start)
        let kept = try await store.find(other, at: start)
        return ended == nil && kept != nil
    }

    public static func copying(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let alice = try account("alice@example.com")
        let session = try await open(store, for: "alice@example.com", at: start)
        let second = Login.Session(token: secret())
        let later = after(.seconds(10))
        let copy = try await store.copy(session.digest, to: second, browser: secret(), agent: "other", at: later)
        let found = try await store.find(second, at: later)
        let lapsed = try await store.copy(
            session.digest,
            to: Login.Session(token: secret()),
            browser: secret(),
            agent: "other",
            at: after(Login.Session.lifetime)
        )
        return copy == found && found?.account == alice && found?.expiry == after(Login.Session.lifetime)
            && found?.proofs == [Login.Proof(.emailCode, at: start, spent: true)] && found?.started == later && lapsed == nil
    }

    public static func forgetting(_ make: Make) async throws(Login.Session.Store.Failure) -> Bool {
        let store = try await make()
        let session = try await open(store, for: "alice@example.com", at: start)
        let stranger = try await open(store, for: "bob@example.com", at: start)
        try await store.forget(account("alice@example.com"))
        let gone = try await store.find(session, at: start)
        let kept = try await store.find(stranger, at: start)
        return gone == nil && kept != nil
    }
}
