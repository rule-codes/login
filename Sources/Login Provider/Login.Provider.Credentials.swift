#if Provider
    public import Login

    extension Login.Provider {
        @frozen public enum Credentials: Hashable, Sendable {
            case basic
            case body
        }
    }
#endif
