#if Passkey
    public import Login

    extension Login.Passkey.Store {
        @frozen public enum Failure: Swift.Error, Hashable {
            case unavailable
        }
    }
#endif
