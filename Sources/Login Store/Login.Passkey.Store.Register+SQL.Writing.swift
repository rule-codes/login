#if Store
    internal import Byte
    internal import Cardinal
    internal import Email_Account
    internal import IETF_RFC_4648
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL
    public import SQL_Interface
    import SQL_Macros
    internal import Time
    internal import W3C_WebAuthn

    extension Login.Passkey.Store.Register: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Void) throws(ISO.`9075`.`3`.Error) -> Login.Passkey.Entry? {
            let data: W3C.WebAuthn.ClientData
            do throws(W3C.WebAuthn.Error) {
                data = try W3C.WebAuthn.ClientData(json: asked.attestation.client)
            } catch {
                return nil
            }
            guard let challenge = try Login.Passkey.Challenge.Record.take(data.challenge, connection),
                challenge.expires > asked.moment,
                challenge.account == asked.account.description
            else { return nil }
            let credential: W3C.WebAuthn.Credential
            do throws(W3C.WebAuthn.Error) {
                credential = try W3C.WebAuthn.Registration.verify(
                    clientDataJSON: asked.attestation.client,
                    attestationObject: asked.attestation.object,
                    challenge: data.challenge,
                    relyingParty: asked.relyingParty
                )
            } catch {
                return nil
            }
            let id = Login.Passkey.Record.text(credential.id)
            guard try Login.Passkey.Record.identified(id).fetch.count(connection) == .zero else { return nil }
            let given = String(asked.attestation.name.prefix(Login.Passkey.Entry.length))
            let row = Login.Passkey.Record(
                id: id,
                account: asked.account.description,
                key: credential.publicKey.map(Byte.init(_:)).hex(case: .lower),
                counter: Int(credential.signCount),
                aaguid: credential.aaguid.hex,
                eligible: credential.backupEligible,
                synced: credential.backedUp,
                attestation: credential.attestationFormat,
                transports: asked.attestation.transports.map(\.rawValue).joined(separator: ","),
                name: given.isEmpty ? asked.names[credential.aaguid] ?? Login.Passkey.Entry.unnamed : given,
                created: asked.moment,
                used: nil,
                flagged: false
            )
            try Login.Passkey.Record.insert { row }.execute(connection)
            return row.entry
        }
    }
#endif
