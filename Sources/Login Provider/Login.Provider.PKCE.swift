#if Provider
    public import Login

    extension Login.Provider {
        @frozen public enum PKCE: Hashable, Sendable {
            case required
            case optional
        }
    }
#endif
