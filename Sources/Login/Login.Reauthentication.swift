public import Time

extension Login {
    public struct Reauthentication: Hashable, Sendable {
        public let ways: [Factor]

        public init(holding held: Set<Factor>, passkey policy: Passkey.Policy) {
            if policy == .required && held.contains(.passkey) {
                ways = [.passkey]
                return
            }
            var ways: [Factor] = []
            if held.contains(.passkey) {
                ways.append(.passkey)
            } else if held.contains(.authenticatorApp) {
                ways.append(.authenticatorApp)
            }
            if held.contains(.recoveryCode) { ways.append(.recoveryCode) }
            self.ways = ways
        }
    }
}

extension Login.Reauthentication {
    public func isMet(by grant: Login.Grant, at now: Time.Instant, window: Duration = Login.Grant.stepUp) -> Bool {
        grant.proofs.contains { proof in
            proof.instant <= now && now - proof.instant <= window && (ways.isEmpty || ways.contains(proof.factor))
        }
    }
}
