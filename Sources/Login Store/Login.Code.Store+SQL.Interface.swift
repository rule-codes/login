#if Store
    public import ISO_9075_Call_Level_Interface
    public import Login
    public import SQL
    public import SQL_Interface

    extension Login.Code.Store: SQL.Interface {
        public typealias Context = Login.Code.Policy

        public init(database: some ISO.`9075`.Database, policy: Login.Code.Policy) {
            self.init(over: database, in: { policy })
        }
    }
#endif
