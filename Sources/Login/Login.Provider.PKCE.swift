extension Login.Provider {
    @frozen public enum PKCE: Hashable, Sendable {
        case required
        case optional
    }
}
