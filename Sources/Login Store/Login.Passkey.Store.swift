#if Store
    public import Login
    public import Login_Passkey
    public import SQL
    import SQL_Macros

    extension Login.Passkey.Store {
        public static var statements: [SQL.Expression<Void>] {
            [
                #sql(
                    """
                    CREATE TABLE "passkeys" (
                        "id" text NOT NULL PRIMARY KEY,
                        "email" text NOT NULL,
                        "publicKey" text NOT NULL,
                        "signCount" bigint NOT NULL,
                        "aaguid" text NOT NULL,
                        "backupEligible" boolean NOT NULL,
                        "backedUp" boolean NOT NULL,
                        "attestation" text NOT NULL,
                        "transports" text NOT NULL,
                        "name" text NOT NULL,
                        "created" bigint NOT NULL,
                        "used" bigint,
                        "flagged" boolean NOT NULL
                    )
                    """,
                    as: Void.self
                ),
                #sql(
                    """
                    CREATE INDEX "passkeysByAccount" ON "passkeys" ("email", "created")
                    """,
                    as: Void.self
                ),
                #sql(
                    """
                    CREATE TABLE "challenges" (
                        "digest" text NOT NULL PRIMARY KEY,
                        "email" text NOT NULL,
                        "binding" text NOT NULL,
                        "expires" bigint NOT NULL
                    )
                    """,
                    as: Void.self
                ),
            ]
        }
    }
#endif
