internal import Time

extension Array where Element == Login.Proof {
    private static var spent: String { ":spent" }

    public init(encoded text: String) {
        self = []
        var rest = text[...]
        while !rest.isEmpty {
            let item = rest.prefix { $0 != "," }
            rest = rest.drop { $0 != "," }.dropFirst()
            let spent = item.hasSuffix(Self.spent)
            let proof = spent ? item.dropLast(Self.spent.count) : item
            guard let at = proof.firstIndex(of: "@"), let factor = Login.Factor(rawValue: String(proof[..<at])),
                let seconds = Int64(proof[proof.index(after: at)...])
            else { continue }
            append(Login.Proof(factor, at: Time.Instant(secondsSinceUnixEpoch: seconds), spent: spent))
        }
    }

    public var encoded: String {
        map { "\($0.factor.rawValue)@\($0.instant.seconds)" + ($0.spent ? Self.spent : "") }.joined(separator: ",")
    }
}
