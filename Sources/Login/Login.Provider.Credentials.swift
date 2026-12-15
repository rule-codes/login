extension Login.Provider {
    @frozen public enum Credentials: Hashable, Sendable {
        case basic
        case body
    }
}
