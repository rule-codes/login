#if Passkey
    public import Login

    extension Login.Passkey {
        public struct Backup: Hashable, Sendable {
            public let eligible: Bool
            public let synced: Bool

            public init(eligible: Bool, synced: Bool) {
                self.eligible = eligible
                self.synced = synced
            }
        }
    }
#endif
