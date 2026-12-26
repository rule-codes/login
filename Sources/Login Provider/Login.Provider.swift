#if Provider
    public import IETF_RFC_3986
    public import IETF_RFC_6749
    public import Login
    import Product_Macro

    extension Login {
        @Memberwise
        public struct Provider: Hashable, Sendable {
            public let name: String
            public let endpoint: Endpoint
            public let scope: IETF.RFC.`6749`.Scope
            public let credentials: Credentials
            public let pkce: PKCE
        }
    }

    extension Login.Provider {
        public func authorization(
            client: IETF.RFC.`6749`.Client.Identifier,
            redirect: IETF.RFC.`3986`.URI,
            state: IETF.RFC.`6749`.State,
            scope: IETF.RFC.`6749`.Scope? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Authorization.Request {
            try IETF.RFC.`6749`.Authorization.Request(
                clientID: client,
                redirectURI: redirect,
                scope: scope ?? self.scope,
                state: state,
                extensions: extensions
            )
        }

        public func uri(_ request: IETF.RFC.`6749`.Authorization.Request) -> IETF.RFC.`3986`.URI {
            request.uri(endpoint: endpoint.authorization)
        }

        public func token(
            code: IETF.RFC.`6749`.Authorization.Code,
            redirect: IETF.RFC.`3986`.URI,
            client: IETF.RFC.`6749`.Client.Password,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) -> Exchange {
            switch credentials {
            case .basic:
                Exchange(
                    endpoint: endpoint.token,
                    request: try IETF.RFC.`6749`.Token.Request(code: code, redirectURI: redirect, extensions: extensions),
                    basic: client.basic
                )

            case .body:
                Exchange(
                    endpoint: endpoint.token,
                    request: try IETF.RFC.`6749`.Token.Request(
                        code: code,
                        redirectURI: redirect,
                        clientID: client.identifier,
                        extensions: client.parameters.filter { $0.name != "client_id" } + extensions
                    ),
                    basic: nil
                )
            }
        }
    }
#endif
