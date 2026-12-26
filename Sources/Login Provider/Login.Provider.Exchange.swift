#if Provider
    public import IETF_RFC_3986
    public import IETF_RFC_6749
    public import Login

    extension Login.Provider {
        public struct Exchange: Hashable, Sendable {
            public let endpoint: IETF.RFC.`3986`.URI
            public let request: IETF.RFC.`6749`.Token.Request
            public let basic: IETF.RFC.`7617`.Basic?

            public init(endpoint: IETF.RFC.`3986`.URI, request: IETF.RFC.`6749`.Token.Request, basic: IETF.RFC.`7617`.Basic?) {
                self.endpoint = endpoint
                self.request = request
                self.basic = basic
            }
        }
    }

    extension Login.Provider.Exchange {
        public static var accept: String { "application/json" }

        public var body: String { request.body }

        public var authorization: String? { basic?.authorizationHeaderValue() }
    }
#endif
