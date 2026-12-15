public import Time

extension Login {
    public struct Proof: Hashable, Sendable {
        public let factor: Factor
        public let instant: Time.Instant

        public init(_ factor: Factor, at instant: Time.Instant) {
            self.factor = factor
            self.instant = instant
        }
    }
}
