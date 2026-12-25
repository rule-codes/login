public import Cardinal
public import Email_Account
public import NIST_FIPS_180
import Product_Macro
public import Time

extension Login.Session {
    @Memberwise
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
    }
}
