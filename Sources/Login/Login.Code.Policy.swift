internal import Byte
public import Cardinal
public import Email
public import NIST_FIPS_180

extension Login.Code {
    public struct Policy: Hashable, Sendable {
        public let alphabet: Alphabet
        public let length: Cardinal
        public let lifetime: Duration
        public let gap: Duration
        public let attempts: Cardinal?
        public let window: Window?

        public init(
            alphabet: Alphabet,
            length: Cardinal,
            lifetime: Duration,
            gap: Duration = .zero,
            attempts: Cardinal? = nil,
            window: Window? = nil
        ) {
            self.alphabet = alphabet
            self.length = length
            self.lifetime = lifetime
            self.gap = gap
            self.attempts = attempts
            self.window = window
        }
    }
}

extension Login.Code.Policy {
    public func draw(using generator: inout some RandomNumberGenerator) -> Login.Code {
        var text = ""
        for _ in 0..<UInt(length) {
            text.append(alphabet.letters[Int.random(in: 0..<alphabet.letters.count, using: &generator)])
        }
        return Login.Code(text: text)
    }

    public func code(_ input: some StringProtocol) -> Login.Code? {
        let text = String(input.filter { !$0.isWhitespace && $0 != "-" }).uppercased()
        guard !text.isEmpty, text.count == Int(clamping: length), text.allSatisfy({ alphabet.letters.contains($0) }) else { return nil }
        return Login.Code(text: text)
    }

    public func digest(_ code: Login.Code, for address: Email.Address) -> NIST.FIPS.`180`.Digest {
        NIST.FIPS.`180`.SHA256.digest("\(address.address.lowercased()):\(code.text)".utf8.map(Byte.init(bitPattern:)))
    }
}
