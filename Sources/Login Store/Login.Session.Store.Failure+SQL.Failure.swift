#if Store
    public import ISO_9075_3
    public import Login
    public import SQL

    extension Login.Session.Store.Failure: SQL.Failure {
        public init(_ error: ISO.`9075`.`3`.Error) {
            self = .unavailable
        }
    }
#endif
