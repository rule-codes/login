public import Login

extension Login.Code.Store {
    public enum Laws {}
}

extension Login.Code.Store.Laws {
    public typealias Make = @Sendable (Login.Code.Policy) async throws(Login.Code.Store.Failure) -> Login.Code.Store

    static let start = Time.Instant(secondsSinceUnixEpoch: 1_800_000_000)

    static var policy: Login.Code.Policy {
        Login.Code.Policy(alphabet: Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789"), length: 6, lifetime: .seconds(600), gap: .seconds(60), attempts: 1)
    }

    static func address(_ text: String) -> Email.Address {
        do {
            return try Email.Address(text)
        } catch {
            preconditionFailure("\(text) is an address")
        }
    }

    static func code(_ text: String) -> Login.Code {
        guard let code = policy.code(text) else { preconditionFailure("\(text) is a code of the laws' policy") }
        return code
    }

    public static func once(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = address("alice@example.com")
        guard try await store.issue(code("ABCDEF"), to: alice, at: start) == .issued else { return false }
        let first = try await store.redeem(code("ABCDEF"), for: alice, at: start + .seconds(1))
        let second = try await store.redeem(code("ABCDEF"), for: alice, at: start + .seconds(2))
        return first == .redeemed && second == .refused
    }

    public static func attempt(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        let wrong = try await store.redeem(code("ZZZZZZ"), for: alice, at: start + .seconds(1))
        let right = try await store.redeem(code("ABCDEF"), for: alice, at: start + .seconds(2))
        return wrong == .refused && right == .refused
    }

    public static func expiry(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        return try await store.redeem(code("ABCDEF"), for: alice, at: start + .seconds(600)) == .refused
    }

    public static func gap(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        let second = try await store.issue(code("GHJKLM"), to: alice, at: start + .seconds(20))
        let kept = try await store.redeem(code("ABCDEF"), for: alice, at: start + .seconds(21))
        return second == .wait(.seconds(40)) && kept == .redeemed
    }

    public static func replacement(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        let alice = address("alice@example.com")
        _ = try await store.issue(code("ABCDEF"), to: alice, at: start)
        let second = try await store.issue(code("GHJKLM"), to: alice, at: start + .seconds(60))
        let old = try await store.redeem(code("ABCDEF"), for: alice, at: start + .seconds(61))
        let new = try await store.issue(code("NPQRST"), to: alice, at: start + .seconds(121))
        let current = try await store.redeem(code("NPQRST"), for: alice, at: start + .seconds(122))
        return second == .issued && old == .refused && new == .issued && current == .redeemed
    }

    public static func window(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let limited = Login.Code.Policy(
            alphabet: Array("0123456789"),
            length: 6,
            lifetime: .seconds(900),
            window: .init(span: .seconds(86_400), requests: 2, failures: 20)
        )
        let store = try await make(limited)
        let alice = address("alice@example.com")
        guard let one = limited.code("111111"), let two = limited.code("222222"), let three = limited.code("333333") else { return false }
        let first = try await store.issue(one, to: alice, at: start)
        let second = try await store.issue(two, to: alice, at: start + .seconds(1))
        let third = try await store.issue(three, to: alice, at: start + .seconds(2))
        let nextDay = try await store.issue(three, to: alice, at: start + .seconds(86_400))
        return first == .issued && second == .issued && third == .limited && nextDay == .issued
    }

    public static func failures(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let limited = Login.Code.Policy(
            alphabet: Array("0123456789"),
            length: 6,
            lifetime: .seconds(900),
            window: .init(span: .seconds(86_400), requests: 20, failures: 2)
        )
        let store = try await make(limited)
        let alice = address("alice@example.com")
        guard let one = limited.code("111111"), let two = limited.code("222222"), let wrong = limited.code("999999") else { return false }
        _ = try await store.issue(one, to: alice, at: start)
        _ = try await store.redeem(wrong, for: alice, at: start + .seconds(1))
        _ = try await store.redeem(wrong, for: alice, at: start + .seconds(2))
        let spent = try await store.redeem(one, for: alice, at: start + .seconds(3))
        let again = try await store.issue(two, to: alice, at: start + .seconds(4))
        let carried = try await store.redeem(two, for: alice, at: start + .seconds(5))
        let nextDay = try await store.issue(one, to: alice, at: start + .seconds(86_400))
        let cleared = try await store.redeem(one, for: alice, at: start + .seconds(86_401))
        return spent == .refused && again == .issued && carried == .refused && nextDay == .issued && cleared == .redeemed
    }

    public static func caseless(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        _ = try await store.issue(code("ABCDEF"), to: address("Alice@Example.com"), at: start)
        return try await store.redeem(code("abcdef"), for: address("alice@example.com"), at: start + .seconds(1)) == .redeemed
    }

    public static func apart(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let store = try await make(policy)
        _ = try await store.issue(code("ABCDEF"), to: address("alice@example.com"), at: start)
        return try await store.redeem(code("ABCDEF"), for: address("bob@example.com"), at: start + .seconds(1)) == .refused
    }

    public static func forgetting(_ make: Make) async throws(Login.Code.Store.Failure) -> Bool {
        let limited = Login.Code.Policy(
            alphabet: Array("0123456789"),
            length: 6,
            lifetime: .seconds(900),
            window: .init(span: .seconds(86_400), requests: 1, failures: 20)
        )
        let store = try await make(limited)
        let alice = address("alice@example.com")
        guard let one = limited.code("111111"), let two = limited.code("222222") else { return false }
        _ = try await store.issue(one, to: alice, at: start)
        try await store.forget(address("Alice@Example.com"))
        let old = try await store.redeem(one, for: alice, at: start + .seconds(1))
        let again = try await store.issue(two, to: alice, at: start + .seconds(2))
        return old == .refused && again == .issued
    }
}
