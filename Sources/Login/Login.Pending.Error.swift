extension Login.Pending {
    public enum Error: Swift.Error, Hashable, Sendable {
        case mismatch
        case binding
        case expired
        case exhausted
        case factor(Login.Factor)
    }
}
