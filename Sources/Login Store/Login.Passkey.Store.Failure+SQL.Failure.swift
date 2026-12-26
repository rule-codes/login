#if Store
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL

    extension Login.Passkey.Store.Failure: SQL.Failure {
        public init(_ error: ISO.`9075`.`3`.Error) {
            self = .unavailable
        }
    }
#endif
