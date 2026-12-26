#if Provider
    public import Email
    public import IETF_RFC_3986
    public import Login
    import Product_Macro

    extension Login.Provider {
        @Memberwise
        public struct Profile: Hashable, Sendable {
            public let provider: String
            public let subject: Subject
            @Default(nil) public let name: String?
            @Default(nil) public let username: String?
            @Default(nil) public let email: Email.Address?
            @Default(nil) public let picture: IETF.RFC.`3986`.URI?
        }
    }
#endif
