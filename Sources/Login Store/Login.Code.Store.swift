#if Store
    public import Login
    public import SQL
    import SQL_Macros

    extension Login.Code.Store {
        public static var statements: [SQL.Expression<Void>] {
            [
                #sql(
                    """
                    CREATE TABLE "login_codes" (
                        "address" text NOT NULL PRIMARY KEY,
                        "digest" text NOT NULL,
                        "issued" timestamp with time zone NOT NULL,
                        "expires" timestamp with time zone NOT NULL,
                        "attempts" integer NOT NULL,
                        "window_start" timestamp with time zone NOT NULL,
                        "requests" integer NOT NULL,
                        "failures" integer NOT NULL
                    )
                    """,
                    as: Void.self
                )
            ]
        }
    }
#endif
