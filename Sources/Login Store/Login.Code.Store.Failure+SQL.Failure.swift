#if Store
    public import ISO_9075_Call_Level_Interface
    public import Login
    public import SQL

    extension Login.Code.Store.Failure: SQL.Failure {
        public init(_ error: ISO.`9075`.Error) {
            self = .unavailable
        }
    }
#endif
