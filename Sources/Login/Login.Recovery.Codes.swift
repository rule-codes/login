internal import ASCII
internal import Byte
internal import IETF_RFC_4648
public import NIST_FIPS_180

extension Login.Recovery {
    public struct Codes: Hashable, Sendable {
        public let digests: [NIST.FIPS.`180`.Digest]

        public init(digests: [NIST.FIPS.`180`.Digest]) {
            self.digests = digests
        }
    }
}

extension Login.Recovery.Codes {
    public static var count: Int { 10 }

    public static func generate(using generator: inout some RandomNumberGenerator) -> (codes: [String], stored: Self) {
        var codes: [String] = []
        codes.reserveCapacity(count)
        for _ in 0..<count {
            let bytes = [Byte].random(count: 10, using: &generator)
            let letters = IETF.RFC.`4648`.Base32.encode(bytes, padding: .omitted)
            let text = String(decoding: letters.map { $0.underlying }, as: UTF8.self).lowercased()
            var code = ""
            for (place, letter) in text.enumerated() {
                if place > 0 && place.isMultiple(of: 4) { code.append("-") }
                code.append(letter)
            }
            codes.append(code)
        }
        return (codes, Self(digests: codes.map(Self.digest)))
    }

    public static func normalized(_ input: String) -> String {
        var result = ""
        for character in input {
            for lower in character.lowercased() {
                switch lower {
                case " ", "-": continue
                case "0": result.append("o")
                case "1": result.append("l")
                default: result.append(lower)
                }
            }
        }
        return result
    }

    public var remaining: Int { digests.count }

    public func redeem(_ input: String) -> Self? {
        let candidate = Self.digest(input)
        var matched: Int?
        for index in digests.indices where digests[index] == candidate && matched == nil {
            matched = index
        }
        guard let matched else { return nil }
        var left: [NIST.FIPS.`180`.Digest] = []
        left.reserveCapacity(digests.count)
        for index in digests.indices where index != matched {
            left.append(digests[index])
        }
        return Self(digests: left)
    }

    static func digest(_ code: String) -> NIST.FIPS.`180`.Digest {
        NIST.FIPS.`180`.SHA256.digest(normalized(code).utf8.map(Byte.init(bitPattern:)))
    }
}
