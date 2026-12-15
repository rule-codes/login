public import NIST_SP_800_63B

extension Login {
    @frozen public enum Factor: String, Hashable, Sendable, CaseIterable {
        case emailCode = "email-code"
        case provider
        case passkey
        case authenticatorApp = "authenticator-app"
        case recoveryCode = "recovery-code"
    }
}

extension Login.Factor {
    public var isSecond: Bool {
        switch self {
        case .passkey, .authenticatorApp, .recoveryCode: true
        case .emailCode, .provider: false
        }
    }

    public var authenticator: NIST.SP.`800`.`63B`.Authenticator? {
        switch self {
        case .passkey: .multiFactorCryptographic
        case .authenticatorApp: .singleFactorOTP
        case .recoveryCode: .lookUpSecret
        case .emailCode, .provider: nil
        }
    }
}
