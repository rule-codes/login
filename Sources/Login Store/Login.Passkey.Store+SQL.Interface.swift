#if Store
    public import ISO_9075_3
    public import Login
    public import Login_Passkey
    public import SQL
    public import SQL_Interface

    extension Login.Passkey.Store: SQL.Interface {
        public init(database: some ISO.`9075`.`3`.Database) {
            self.init(over: database)
        }
    }
#endif
