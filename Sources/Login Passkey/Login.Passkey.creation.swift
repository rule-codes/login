#if Passkey
    internal import Byte
    public import Email_Account
    public import Login
    public import Secret
    public import W3C_WebAuthn

    extension Login.Passkey {
        public static func creation(
            for account: Email.Account,
            handle: [UInt8],
            challenge: Secret,
            excluding held: [Login.Passkey.Entry],
            relyingParty: W3C.WebAuthn.RelyingParty
        ) throws(W3C.WebAuthn.CreationOptions.Error) -> [UInt8] {
            try W3C.WebAuthn.CreationOptions(
                relyingParty: relyingParty,
                userID: handle,
                userName: account.description,
                userDisplayName: account.description,
                challenge: challenge.bytes.map(\.bitPattern),
                excludeCredentials: held.map { W3C.WebAuthn.CredentialDescriptor(id: $0.id, transports: $0.transports) }
            ).json
        }

        public static func request(
            challenge: Secret,
            relyingParty: W3C.WebAuthn.RelyingParty
        ) throws(W3C.WebAuthn.RequestOptions.Error) -> [UInt8] {
            try W3C.WebAuthn.RequestOptions(relyingParty: relyingParty, challenge: challenge.bytes.map(\.bitPattern)).json
        }
    }
#endif
