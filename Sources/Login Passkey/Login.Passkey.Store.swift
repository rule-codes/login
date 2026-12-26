#if Passkey
    public import Cardinal
    public import Email_Account
    public import Interface
    public import Login
    public import Secret
    public import Time
    public import W3C_WebAuthn

    extension Login.Passkey {
        @Interface(inputConformances: ["Swift.Sendable"])
        public struct Store: Store.Interface, Sendable {
            public protocol Interface {
                func challenge(
                    _ secret: Secret,
                    for account: Email.Account?,
                    browser: Secret?,
                    at moment: Time.Instant
                ) async throws(Login.Passkey.Store.Failure)

                func register(
                    _ attestation: Login.Passkey.Attestation,
                    for account: Email.Account,
                    relyingParty: W3C.WebAuthn.RelyingParty,
                    names: [W3C.WebAuthn.AAGUID: String],
                    at moment: Time.Instant
                ) async throws(Login.Passkey.Store.Failure) -> Login.Passkey.Entry?

                func verify(
                    _ assertion: Login.Passkey.Assertion,
                    for account: Email.Account,
                    handle: [UInt8]?,
                    browser: Secret,
                    relyingParty: W3C.WebAuthn.RelyingParty,
                    at moment: Time.Instant
                ) async throws(Login.Passkey.Store.Failure) -> Bool

                func list(_ account: Email.Account, limit: Cardinal) async throws(Login.Passkey.Store.Failure) -> [Login.Passkey.Entry]

                func find(_ credential: [UInt8], for account: Email.Account) async throws(Login.Passkey.Store.Failure) -> Login.Passkey.Entry?

                func owner(_ credential: [UInt8]) async throws(Login.Passkey.Store.Failure) -> Email.Account?

                func rename(_ credential: [UInt8], for account: Email.Account, to name: String) async throws(Login.Passkey.Store.Failure) -> Bool

                func remove(_ credential: [UInt8], for account: Email.Account) async throws(Login.Passkey.Store.Failure) -> Login.Passkey.Entry?

                func forget(_ account: Email.Account) async throws(Login.Passkey.Store.Failure)
            }
        }
    }
#endif
