#if Passkey
    public import Login

    extension Login.Passkey.Challenge {
        public enum Error: Swift.Error, Hashable {
            case mismatch
            case expired
        }
    }
#endif
