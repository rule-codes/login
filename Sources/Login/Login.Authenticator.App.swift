public import Byte
public import Google_Key_Uri_Format
public import IETF_RFC_6238
public import Time

extension Login.Authenticator {
    public struct App: Sendable {
        public let secret: [Byte]
        let totp: IETF.RFC.`6238`.TOTP

        public init(secret: [Byte]) throws(IETF.RFC.`6238`.Error) {
            self.secret = secret
            self.totp = try IETF.RFC.`6238`.TOTP(secret: secret.map(\.bitPattern))
        }
    }
}

extension Login.Authenticator.App {
    public static func enroll(using generator: inout some RandomNumberGenerator) -> Self {
        var secret: [Byte] = []
        for _ in 0..<20 {
            secret.append(Byte(bitPattern: UInt8.random(in: 0...255, using: &generator)))
        }
        do throws(IETF.RFC.`6238`.Error) {
            return try Self(secret: secret)
        } catch {
            preconditionFailure("a 20-byte secret always makes a generator: \(error)")
        }
    }

    public func key(issuer: String, account: String) throws(Google.Key.URI.Format.Error) -> Google.Key.URI.Format.Key {
        Google.Key.URI.Format.Key(
            kind: .totp(period: Google.Key.URI.Format.Key.period),
            label: try Google.Key.URI.Format.Label(issuer: issuer, account: account),
            secret: secret,
            issuer: issuer
        )
    }

    public func verify(_ code: String, at now: Time.Instant, after lastStep: UInt64?) -> UInt64? {
        let digits = code.filter { $0 != " " }
        let step: UInt64
        do throws(IETF.RFC.`6238`.Error) {
            guard let validated = try totp.validate(digits, at: now.seconds, window: 1) else { return nil }
            step = validated
        } catch {
            return nil
        }
        if let lastStep, step <= lastStep { return nil }
        return step
    }
}
