public import Cardinal
public import Email_Account
public import Interface
public import NIST_FIPS_180
public import Secret
public import Time

extension Login.Session {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct Store: Store.Interface, Sendable {
        public protocol Interface {
            func open(
                _ session: Login.Session,
                for account: Email.Account,
                proofs: [Login.Proof],
                browser: Secret,
                agent: String,
                at moment: Time.Instant
            ) async throws(Login.Session.Store.Failure)

            func copy(
                _ digest: NIST.FIPS.`180`.Digest,
                to session: Login.Session,
                browser: Secret,
                agent: String,
                at moment: Time.Instant
            ) async throws(Login.Session.Store.Failure) -> Login.Session.Entry?

            func find(_ session: Login.Session, at moment: Time.Instant) async throws(Login.Session.Store.Failure) -> Login.Session.Entry?

            func touch(_ digest: NIST.FIPS.`180`.Digest, at moment: Time.Instant) async throws(Login.Session.Store.Failure)

            func fail(_ digest: NIST.FIPS.`180`.Digest) async throws(Login.Session.Store.Failure) -> Bool

            func prove(_ digest: NIST.FIPS.`180`.Digest, with proofs: [Login.Proof]) async throws(Login.Session.Store.Failure)

            func spend(_ digest: NIST.FIPS.`180`.Digest, factor: Login.Factor, at moment: Time.Instant) async throws(Login.Session.Store.Failure) -> Bool

            func end(_ digest: NIST.FIPS.`180`.Digest) async throws(Login.Session.Store.Failure)

            func list(
                _ account: Email.Account,
                at moment: Time.Instant,
                limit: Cardinal
            ) async throws(Login.Session.Store.Failure) -> [Login.Session.Entry]

            func close(
                _ digest: NIST.FIPS.`180`.Digest,
                for account: Email.Account,
                keeping current: NIST.FIPS.`180`.Digest
            ) async throws(Login.Session.Store.Failure) -> Login.Session.Entry?

            func sweep(_ account: Email.Account, keeping current: NIST.FIPS.`180`.Digest) async throws(Login.Session.Store.Failure) -> Cardinal

            func forget(_ account: Email.Account) async throws(Login.Session.Store.Failure)
        }
    }
}
