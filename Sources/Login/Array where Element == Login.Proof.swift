internal import Time

extension Array where Element == Login.Proof {
    public init(encoded text: String) {
        self = []
        var rest = text[...]
        while !rest.isEmpty {
            let item = rest.prefix { $0 != "," }
            rest = rest[item.endIndex...].dropFirst()
            guard let at = item.firstIndex(of: "@"), let factor = Login.Factor(rawValue: String(item[..<at])),
                let seconds = Int64(item[item.index(after: at)...])
            else { continue }
            append(Login.Proof(factor, at: Time.Instant(secondsSinceUnixEpoch: seconds)))
        }
    }

    public var encoded: String {
        map { "\($0.factor.rawValue)@\($0.instant.seconds)" }.joined(separator: ",")
    }
}
