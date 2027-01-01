#if Passkey
    public import Byte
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
        ) throws(W3C.WebAuthn.CreationOptions.Error) -> [Byte] {
            try W3C.WebAuthn.CreationOptions(
                relyingParty: relyingParty,
                userID: handle,
                userName: account.description,
                userDisplayName: account.description,
                challenge: challenge.bytes,
                excludeCredentials: held.map { W3C.WebAuthn.CredentialDescriptor(id: $0.id, transports: $0.transports) }
            ).json
        }

        public static func request(
            challenge: Secret,
            relyingParty: W3C.WebAuthn.RelyingParty
        ) throws(W3C.WebAuthn.RequestOptions.Error) -> [Byte] {
            try W3C.WebAuthn.RequestOptions(relyingParty: relyingParty, challenge: challenge.bytes).json
        }
    }
#endif
