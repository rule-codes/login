extension Login.Passkey.Challenge {
    public enum Error: Swift.Error, Hashable, Sendable {
        case mismatch
        case expired
    }
}
