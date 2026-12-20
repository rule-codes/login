internal import ASCII
internal import Byte
internal import IETF_RFC_4648
public import NIST_FIPS_180_4

extension Login.Recovery {
    public struct Codes: Hashable, Sendable {
        public let digests: [NIST.FIPS.`180`.`4`.Digest]

        public init(digests: [NIST.FIPS.`180`.`4`.Digest]) {
            self.digests = digests
        }
    }
}

extension Login.Recovery.Codes {
    public static var count: Int { 10 }

    public static func generate(using generator: inout some RandomNumberGenerator) -> (codes: [String], stored: Self) {
        var codes: [String] = []
        for _ in 0..<count {
            var bytes: [Byte] = []
            for _ in 0..<10 {
                bytes.append(Byte(bitPattern: UInt8.random(in: 0...255, using: &generator)))
            }
            let letters = IETF.RFC.`4648`.Base32.encode(bytes, padding: .omitted)
            let text = String(decoding: letters.map(\.underlying), as: UTF8.self).lowercased()
            let groups = stride(from: 0, to: 16, by: 4).map { start in String(text.dropFirst(start).prefix(4)) }
            codes.append(groups.joined(separator: "-"))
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
        var left = digests
        left.remove(at: matched)
        return Self(digests: left)
    }

    static func digest(_ code: String) -> NIST.FIPS.`180`.`4`.Digest {
        NIST.FIPS.`180`.`4`.SHA256.digest(Array(normalized(code).utf8).map(Byte.init(bitPattern:)))
    }
}
