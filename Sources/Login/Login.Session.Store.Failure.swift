extension Login.Session.Store {
    @frozen public enum Failure: Swift.Error, Hashable {
        case unavailable
    }
}
