#if Provider
    public import Login

    extension Login.Provider {
        public struct Subject: Hashable, Sendable {
            public let text: String

            public init(_ text: String) {
                self.text = text
            }
        }
    }
#endif
