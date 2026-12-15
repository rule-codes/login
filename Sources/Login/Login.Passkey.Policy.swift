extension Login.Passkey {
    @frozen public enum Policy: Hashable, Sendable, CaseIterable {
        case required
        case accepted
    }
}
