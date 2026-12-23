#if Store
    public import ISO_9075_Call_Level_Interface
    public import Login
    public import SQL
    public import SQL_Interface

    extension Login.Code.Store.Forget: SQL.Writing {
        public static func answer(_ asked: Input, _ connection: borrowing some SQL.Connection, in _: Login.Code.Policy) throws(ISO.`9075`.Error) {
            let address = asked.address.address.lowercased()
            try Login.Code.Record.where { $0.address.eq(address) }.delete().execute(connection)
        }
    }
#endif
