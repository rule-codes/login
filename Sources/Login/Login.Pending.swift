public import Cardinal
public import NIST_FIPS_180_4
public import Secret
public import Time

extension Login {
    public struct Pending: Hashable, Sendable {
        public let digest: NIST.FIPS.`180`.`4`.Digest
        public let binding: NIST.FIPS.`180`.`4`.Digest
        public let first: Proof
        public let expiry: Time.Instant
        public private(set) var remaining: Cardinal

        public init(
            digest: NIST.FIPS.`180`.`4`.Digest,
            binding: NIST.FIPS.`180`.`4`.Digest,
            first: Proof,
            expiry: Time.Instant,
            remaining: Cardinal
        ) {
            self.digest = digest
            self.binding = binding
            self.first = first
            self.expiry = expiry
            self.remaining = remaining
        }
    }
}

extension Login.Pending {
    public static var lifetime: Duration { .seconds(5 * 60) }

    public static var attempts: Cardinal { 5 }

    public static func begin(
        after first: Login.Proof,
        browser: Secret,
        using generator: inout some RandomNumberGenerator
    ) -> (secret: Secret, pending: Self) {
        let secret = Secret(using: &generator)
        let pending = Self(digest: secret.digest, binding: browser.digest, first: first, expiry: first.instant + lifetime, remaining: attempts)
        return (secret, pending)
    }

    public func check(_ secret: Secret, browser: Secret, at now: Time.Instant) throws(Error) {
        guard digest == secret.digest else { throw .mismatch }
        guard binding == browser.digest else { throw .binding }
        guard now < expiry else { throw .expired }
        guard remaining > .zero else { throw .exhausted }
    }

    public mutating func fail() {
        remaining = remaining.subtract.saturating(.one)
    }

    public func complete(with second: Login.Proof) throws(Error) -> Login.Grant {
        guard second.factor.isSecond else { throw .factor(second.factor) }
        return Login.Grant(proofs: [first, second])
    }
}
