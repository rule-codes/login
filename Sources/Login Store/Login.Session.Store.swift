#if Store
    public import Login
    public import SQL
    import SQL_Macros

    extension Login.Session.Store {
        public static var statements: [SQL.Expression<Void>] {
            [
                #sql(
                    """
                    CREATE TABLE "sessions" (
                        "digest" text NOT NULL PRIMARY KEY,
                        "email" text NOT NULL,
                        "expires" bigint NOT NULL,
                        "proofs" text NOT NULL,
                        "failures" bigint NOT NULL,
                        "browser" text NOT NULL,
                        "agent" text NOT NULL,
                        "started" bigint NOT NULL,
                        "used" bigint NOT NULL
                    )
                    """,
                    as: Void.self
                ),
                #sql(
                    """
                    CREATE INDEX "sessionsByAccount" ON "sessions" ("email", "used")
                    """,
                    as: Void.self
                ),
            ]
        }
    }
#endif
