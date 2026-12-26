#if Passkey
    public import Login

    extension Login.Passkey.Challenge {
        public enum Error: Swift.Error, Hashable, Sendable {
            case mismatch
            case expired
        }
    }
#endif
