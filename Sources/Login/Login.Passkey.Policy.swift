extension Login.Passkey {
    @frozen public enum Policy: Hashable, CaseIterable {
        case required
        case accepted
    }
}
