public import Time

extension Login {
    public struct Grant: Hashable, Sendable {
        public private(set) var proofs: [Proof]

        public init(proofs: [Proof]) {
            self.proofs = proofs
        }
    }
}

extension Login.Grant {
    public static var stepUp: Duration { .seconds(5 * 60) }

    public func isFresh(at now: Time.Instant, window: Duration = Self.stepUp) -> Bool {
        proofs.contains { proof in
            proof.factor.isSecond && proof.instant <= now && now - proof.instant <= window
        }
    }

    public mutating func record(_ proof: Login.Proof) {
        proofs.append(proof)
    }
}
