#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3986
    import IETF_RFC_6749
    import Login
    import Login_Provider
    import Testing

    extension Allocations {
        static var uri: IETF.RFC.`3986`.URI { IETF.RFC.`3986`.URI(unchecked: "https://example.com/a") }

        static var endpoint: Login.Provider.Endpoint {
            Login.Provider.Endpoint(authorization: uri, token: uri, profile: uri)
        }

        static func provider() throws -> Login.Provider {
            Login.Provider(
                name: Login.Provider.Name("example"),
                endpoint: endpoint,
                scope: try IETF.RFC.`6749`.Scope("read"),
                credentials: .body,
                pkce: .required
            )
        }

        @Test
        func `Login.Provider.Endpoint.init(authorization:token:profile:) keeps its addresses`() {
            let uri = Self.uri
            Self.record("Login.Provider.Endpoint.init(authorization:token:profile:)", expected: 0) {
                Benchmark.consume(Login.Provider.Endpoint(authorization: uri, token: uri, profile: uri))
            }
        }

        @Test
        func `Login.Provider.Name.init(_:) keeps its text`() {
            Self.record("Login.Provider.Name.init(_:)", expected: 0) {
                Benchmark.consume(Login.Provider.Name("example"))
            }
        }

        @Test
        func `Login.Provider.init(name:endpoint:scope:credentials:pkce:) keeps its fields`() throws {
            let endpoint = Self.endpoint
            let scope = try IETF.RFC.`6749`.Scope("read")
            let name = Login.Provider.Name("example")
            Self.record("Login.Provider.init(name:endpoint:scope:credentials:pkce:)", expected: 0) {
                Benchmark.consume(Login.Provider(name: name, endpoint: endpoint, scope: scope, credentials: .body, pkce: .required))
            }
        }

        @Test
        func `Login.Provider.authorization(client:redirect:state:scope:extensions:) builds a request`() throws {
            let provider = try Self.provider()
            let client = try IETF.RFC.`6749`.Client.Identifier("client")
            let state = try IETF.RFC.`6749`.State("state")
            let uri = Self.uri
            Self.record("Login.Provider.authorization(client:redirect:state:scope:extensions:)", expected: 0) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try provider.authorization(client: client, redirect: uri, state: state))
                } catch {}
            }
        }

        @Test
        func `Login.Provider.uri(_:) builds the address`() throws {
            let provider = try Self.provider()
            let request = try provider.authorization(
                client: IETF.RFC.`6749`.Client.Identifier("client"),
                redirect: Self.uri,
                state: IETF.RFC.`6749`.State("state")
            )
            Self.record("Login.Provider.uri(_:)", expected: 37) {
                Benchmark.consume(provider.uri(request))
            }
        }

        @Test
        func `Login.Provider.token(code:redirect:client:extensions:) builds an exchange`() throws {
            let provider = try Self.provider()
            let code = try IETF.RFC.`6749`.Authorization.Code("code")
            let client = IETF.RFC.`6749`.Client.Password(
                identifier: try IETF.RFC.`6749`.Client.Identifier("client"),
                secret: try IETF.RFC.`6749`.Client.Secret("secret")
            )
            let uri = Self.uri
            Self.record("Login.Provider.token(code:redirect:client:extensions:)", expected: 2) {
                do throws(IETF.RFC.`6749`.Error) {
                    Benchmark.consume(try provider.token(code: code, redirect: uri, client: client))
                } catch {}
            }
        }

        @Test
        func `Login.Provider.Exchange.init(endpoint:request:basic:) keeps its fields`() throws {
            let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc")
            let uri = Self.uri
            Self.record("Login.Provider.Exchange.init(endpoint:request:basic:)", expected: 0) {
                Benchmark.consume(Login.Provider.Exchange(endpoint: uri, request: request, basic: nil))
            }
        }

        @Test
        func `Login.Provider.Exchange.body writes the form`() throws {
            let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc")
            let exchange = Login.Provider.Exchange(endpoint: Self.uri, request: request, basic: nil)
            Self.record("Login.Provider.Exchange.body", expected: 3) {
                Benchmark.consume(exchange.body)
            }
        }

        @Test
        func `Login.Provider.Exchange.authorization writes the header`() throws {
            let request = try IETF.RFC.`6749`.Token.Request(body: "grant_type=authorization_code&code=abc")
            let exchange = Login.Provider.Exchange(endpoint: Self.uri, request: request, basic: nil)
            Self.record("Login.Provider.Exchange.authorization", expected: 0) {
                Benchmark.consume(exchange.authorization)
            }
        }
    }
#endif
