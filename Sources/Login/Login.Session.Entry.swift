public import Cardinal
public import Email_Account
public import NIST_FIPS_180
public import Time

extension Login.Session {
    public struct Entry: Hashable, Sendable {
        public let digest: NIST.FIPS.`180`.Digest
        public let account: Email.Account
        public let proofs: [Login.Proof]
        public let browser: NIST.FIPS.`180`.Digest
        public let agent: String
        public let started: Time.Instant
        public let used: Time.Instant
        public let expiry: Time.Instant
        public let failures: Cardinal

        public init(
            digest: NIST.FIPS.`180`.Digest,
            account: Email.Account,
            proofs: [Login.Proof],
            browser: NIST.FIPS.`180`.Digest,
            agent: String,
            started: Time.Instant,
            used: Time.Instant,
            expiry: Time.Instant,
            failures: Cardinal
        ) {
            self.digest = digest
            self.account = account
            self.proofs = proofs
            self.browser = browser
            self.agent = agent
            self.started = started
            self.used = used
            self.expiry = expiry
            self.failures = failures
        }
    }
}
