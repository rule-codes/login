extension Login.Code {
    public struct Alphabet: Hashable, Sendable {
        public let letters: [Character]

        public init?(_ letters: [Character]) {
            guard letters.contains(where: { $0 != letters.first }) else { return nil }
            self.letters = letters
        }

        private init(_ first: Character, _ second: Character, _ rest: String) {
            self.letters = [first, second] + rest
        }
    }
}

extension Login.Code.Alphabet {
    public static let digits = Self("0", "1", "23456789")

    package static let letters = Self("A", "B", "CDEFGHJKLMNPQRSTUVWXYZ23456789")
}
