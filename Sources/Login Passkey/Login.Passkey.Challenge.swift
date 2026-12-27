#if Passkey
    public import Login
    public import NIST_FIPS_180
    public import Secret
    public import Time

    extension Login.Passkey {
        public struct Challenge: Hashable, Sendable {
            public let digest: NIST.FIPS.`180`.Digest
            public let expiry: Time.Instant

            public init(digest: NIST.FIPS.`180`.Digest, expiry: Time.Instant) {
                self.digest = digest
                self.expiry = expiry
            }
        }
    }

    extension Login.Passkey.Challenge {
        public static var lifetime: Duration { .seconds(5 * 60) }

        public static func issue(at now: Time.Instant, using generator: inout some RandomNumberGenerator) -> (secret: Secret, challenge: Self) {
            let secret = Secret(using: &generator)
            return (secret, Self(digest: secret.digest, expiry: now.advanced(clamping: lifetime)))
        }

        public func check(_ secret: Secret, at now: Time.Instant) throws(Error) {
            guard digest == secret.digest else { throw .mismatch }
            guard now < expiry else { throw .expired }
        }
    }
#endif
