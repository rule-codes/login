public import Login

extension Login.Code.Store {
    public enum Laws {}
}

extension Login.Code.Store.Laws {
    public typealias Make = @Sendable (Login.Code.Policy) async throws(Login.Code.Store.Failure) -> Login.Code.Store

    static let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)

    static func after(_ delay: Duration) -> Time.Instant { start.advanced(clamping: delay) }

    static var policy: Login.Code.Policy {
        Login.Code.Policy(alphabet: .letters, length: 6, lifetime: .seconds(600), gap: .seconds(60), attempts: 1)
    }

    static func address(_ text: String) throws(Login.Code.Store.Failure) -> Email.Address {
        do {
            return try Email.Address(text)
        } catch {
            throw .unavailable
        }
    }

    static func code(_ text: String) -> Login.Code {
        Login.Code(text: text)
    }

    public static func once(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = try address("alice@example.com")
        guard try await store.issue(code("ABCDEF"), to: alice, at: start) == .issued else { return false }
        let first = try await store.redeem(code("ABCDEF"), for: alice, at: after(.seconds(1)))
        let second = try await store.redeem(code("ABCDEF"), for: alice, at: after(.seconds(2)))
        return first == .redeemed && second == .refused
    }

    public static func attempt(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = try address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        let wrong = try await store.redeem(code("ZZZZZZ"), for: alice, at: after(.seconds(1)))
        let right = try await store.redeem(code("ABCDEF"), for: alice, at: after(.seconds(2)))
        return wrong == .refused && right == .refused
    }

    public static func expiry(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = try address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        return try await store.redeem(code("ABCDEF"), for: alice, at: after(.seconds(600))) == .refused
    }

    public static func gap(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = try address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        let second = try await store.issue(code("GHJKLM"), to: alice, at: after(.seconds(20)))
        let kept = try await store.redeem(code("ABCDEF"), for: alice, at: after(.seconds(21)))
        return second == .wait(.seconds(40)) && kept == .redeemed
    }

    public static func replacement(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = try address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        let second = try await store.issue(code("GHJKLM"), to: alice, at: after(.seconds(60)))
        let old = try await store.redeem(code("ABCDEF"), for: alice, at: after(.seconds(61)))
        let new = try await store.issue(code("NPQRST"), to: alice, at: after(.seconds(121)))
        let current = try await store.redeem(code("NPQRST"), for: alice, at: after(.seconds(122)))
        return second == .issued && old == .refused && new == .issued && current == .redeemed
    }

    public static func window(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let limited = Login.Code.Policy(
            alphabet: .digits,
            length: 6,
            lifetime: .seconds(900),
            window: .init(span: .seconds(86_400), requests: 2, failures: 20)
        )
        let store = try await make(limited)
        let alice = try address("alice@example.com")
        let first = try await store.issue(code("111111"), to: alice, at: start)
        let second = try await store.issue(code("222222"), to: alice, at: after(.seconds(1)))
        let third = try await store.issue(code("333333"), to: alice, at: after(.seconds(2)))
        let nextDay = try await store.issue(code("333333"), to: alice, at: after(.seconds(86_400)))
        return first == .issued && second == .issued && third == .limited && nextDay == .issued
    }

    public static func failures(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let limited = Login.Code.Policy(
            alphabet: .digits,
            length: 6,
            lifetime: .seconds(900),
            window: .init(span: .seconds(86_400), requests: 20, failures: 2)
        )
        let store = try await make(limited)
        let alice = try address("alice@example.com")
        _ = try await store.issue(code("111111"), to: alice, at: start)
        _ = try await store.redeem(code("999999"), for: alice, at: after(.seconds(1)))
        _ = try await store.redeem(code("999999"), for: alice, at: after(.seconds(2)))
        let spent = try await store.redeem(code("111111"), for: alice, at: after(.seconds(3)))
        let again = try await store.issue(code("222222"), to: alice, at: after(.seconds(4)))
        let carried = try await store.redeem(code("222222"), for: alice, at: after(.seconds(5)))
        let nextDay = try await store.issue(code("111111"), to: alice, at: after(.seconds(86_400)))
        let cleared = try await store.redeem(code("111111"), for: alice, at: after(.seconds(86_401)))
        return spent == .refused && again == .issued && carried == .refused && nextDay == .issued && cleared == .redeemed
    }

    public static func caseless(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        _ = try await store.issue(code("ABCDEF"), to: address("Alice@Example.com"), at: start)
        return try await store.redeem(code("ABCDEF"), for: address("alice@example.com"), at: after(.seconds(1))) == .redeemed
    }

    public static func apart(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        _ = try await store.issue(code("ABCDEF"), to: address("alice@example.com"), at: start)
        return try await store.redeem(code("ABCDEF"), for: address("bob@example.com"), at: after(.seconds(1))) == .refused
    }

    public static func forgetting(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let limited = Login.Code.Policy(
            alphabet: .digits,
            length: 6,
            lifetime: .seconds(900),
            window: .init(span: .seconds(86_400), requests: 1, failures: 20)
        )
        let store = try await make(limited)
        let alice = try address("alice@example.com")
        _ = try await store.issue(code("111111"), to: alice, at: start)
        try await store.forget(address("Alice@Example.com"))
        let old = try await store.redeem(code("111111"), for: alice, at: after(.seconds(1)))
        let again = try await store.issue(code("222222"), to: alice, at: after(.seconds(2)))
        return old == .refused && again == .issued
    }
}
