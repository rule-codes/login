#if Provider
    public import Login

    extension Login.Provider {
        @frozen public enum PKCE: Hashable {
            case required
            case optional
        }
    }
#endif
