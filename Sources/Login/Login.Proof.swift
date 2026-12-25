public import Time

extension Login {
    public struct Proof: Hashable, Sendable {
        public let factor: Factor
        public let instant: Time.Instant
        public let spent: Bool

        public init(_ factor: Factor, at instant: Time.Instant, spent: Bool = false) {
            self.factor = factor
            self.instant = instant
            self.spent = spent
        }
    }
}

extension Login.Proof {
    public var spending: Self { Self(factor, at: instant, spent: true) }
}
