#if Provider
    public import Login

    extension Login.Provider {
        @frozen public enum Credentials: Hashable {
            case basic
            case body
        }
    }
#endif
