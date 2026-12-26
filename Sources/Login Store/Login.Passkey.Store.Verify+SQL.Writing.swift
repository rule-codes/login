#if Store
    internal import Byte
    internal import Email_Account
    internal import IETF_RFC_4648
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    internal import NIST_FIPS_180
    public import SQL
    public import SQL_Interface
    import SQL_Macros
    internal import Secret
    internal import Time
    internal import W3C_WebAuthn

    extension Login.Passkey.Store.Verify: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Bool {
            let data: W3C.WebAuthn.ClientData
            do throws(W3C.WebAuthn.Error) {
                data = try W3C.WebAuthn.ClientData(json: asked.assertion.client)
            } catch {
                return false
            }
            guard let challenge = try Login.Passkey.Challenge.Record.take(data.challenge, connection),
                challenge.expires > asked.moment,
                challenge.account.isEmpty,
                challenge.binding == asked.browser.digest.hex,
                asked.assertion.user == nil || asked.assertion.user == asked.handle
            else { return false }
            let id = Login.Passkey.Record.text(asked.assertion.credential)
            guard let row = try Login.Passkey.Record.owned(id, by: asked.account.description).fetch.one(connection), !row.flagged,
                let key = [Byte](hexEncoded: row.key)?.map(\.underlying),
                let aaguid = W3C.WebAuthn.AAGUID(hex: row.aaguid)
            else { return false }
            let credential = W3C.WebAuthn.Credential(
                id: asked.assertion.credential,
                publicKey: key,
                signCount: UInt32(clamping: row.counter),
                aaguid: aaguid,
                backupEligible: row.eligible,
                backedUp: row.synced,
                userVerified: false,
                attestationFormat: row.attestation
            )
            let updated: W3C.WebAuthn.Credential
            do throws(W3C.WebAuthn.Error) {
                updated = try W3C.WebAuthn.Assertion.verify(
                    clientDataJSON: asked.assertion.client,
                    authenticatorData: asked.assertion.authenticator,
                    signature: asked.assertion.signature,
                    challenge: data.challenge,
                    relyingParty: asked.relyingParty,
                    credential: credential
                )
            } catch {
                if case .counter = error {
                    try Login.Passkey.Record.identified(id).update { $0.flagged = true }.execute(connection)
                }
                return false
            }
            let (counter, synced, moment) = (Int(updated.signCount), updated.backedUp, asked.moment)
            try Login.Passkey.Record.identified(id)
                .update {
                    $0.counter = counter
                    $0.synced = synced
                    $0.used = #bind(Time.Instant?.some(moment), as: Login.Seconds?.self)
                }
                .execute(connection)
            return true
        }
    }
#endif
