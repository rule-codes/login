extension Login {
    @frozen public enum Requirement: String, Hashable, Sendable, CaseIterable {
        case oneFactor = "one-factor"
        case secondFactor = "second-factor"
        case passkey
    }
}

extension Login.Requirement {
    public static var trusted: Set<Login.Factor> { [.passkey] }

    public func isSatisfied(by proofs: [Login.Proof]) -> Bool {
        let factors = Set(proofs.map { $0.factor })
        switch self {
        case .oneFactor:
            return !factors.isEmpty

        case .secondFactor:
            return factors.contains(.passkey) || (factors.contains { !$0.isSecond } && factors.contains(where: { $0.isSecond }))

        case .passkey:
            return factors.contains(.passkey)
        }
    }

    public static func after(
        _ first: Login.Factor,
        holding held: Set<Login.Factor>,
        passkey policy: Login.Passkey.Policy,
        trusting trusted: Set<Login.Factor> = Self.trusted
    ) -> Self {
        if policy == .required && held.contains(.passkey) { return .passkey }
        if trusted.contains(first) { return .oneFactor }
        return held.contains(where: { $0.isSecond }) ? .secondFactor : .oneFactor
    }
}
