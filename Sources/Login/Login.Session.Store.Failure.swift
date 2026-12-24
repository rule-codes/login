extension Login.Session.Store {
    @frozen public enum Failure: Swift.Error, Hashable, Sendable {
        case unavailable
    }
}
