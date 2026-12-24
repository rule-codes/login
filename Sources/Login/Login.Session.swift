public import Cardinal
public import NIST_FIPS_180
public import Secret

extension Login {
    public struct Session: Hashable, Sendable {
        public let token: Secret

        public init(token: Secret) {
            self.token = token
        }
    }
}

extension Login.Session {
    public static var lifetime: Duration { .seconds(30 * 24 * 60 * 60) }

    public static var attempts: Cardinal { 5 }

    public static var precision: Duration { .seconds(5 * 60) }

    public var digest: NIST.FIPS.`180`.Digest { token.digest }
}
