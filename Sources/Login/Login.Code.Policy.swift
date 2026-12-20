internal import Byte
public import Cardinal
public import Email
public import NIST_FIPS_180_4

extension Login.Code {
    public struct Policy: Hashable, Sendable {
        public let alphabet: [Character]
        public let length: Cardinal
        public let lifetime: Duration
        public let gap: Duration
        public let attempts: Cardinal?
        public let window: Window?

        public init(
            alphabet: [Character],
            length: Cardinal,
            lifetime: Duration,
            gap: Duration = .zero,
            attempts: Cardinal? = nil,
            window: Window? = nil
        ) {
            precondition(alphabet.count > 1 && alphabet.count <= 256 && length > .zero, "a code has letters to choose from")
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
        for _ in 0..<Int(clamping: length) {
            text.append(alphabet[Int.random(in: 0..<alphabet.count, using: &generator)])
        }
        return Login.Code(text: text)
    }

    public func code(_ input: some StringProtocol) -> Login.Code? {
        let text = String(input.filter { !$0.isWhitespace && $0 != "-" }).uppercased()
        guard text.count == Int(clamping: length), text.allSatisfy({ alphabet.contains($0) }) else { return nil }
        return Login.Code(text: text)
    }

    public func digest(_ code: Login.Code, for address: Email.Address) -> NIST.FIPS.`180`.`4`.Digest {
        NIST.FIPS.`180`.`4`.SHA256.digest(Array("\(address.address.lowercased()):\(code.text)".utf8).map(Byte.init(bitPattern:)))
    }
}
