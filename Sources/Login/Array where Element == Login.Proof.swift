internal import Time

extension Array where Element == Login.Proof {
    public init(encoded text: String) {
        self = text.split(separator: ",").compactMap { item in
            let parts = item.split(separator: "@")
            guard parts.count == 2, let factor = Login.Factor(rawValue: String(parts[0])),
                let seconds = Int64(parts[1])
            else { return nil }
            return Login.Proof(factor, at: Time.Instant(secondsSinceUnixEpoch: seconds))
        }
    }

    public var encoded: String {
        map { "\($0.factor.rawValue)@\($0.instant.seconds)" }.joined(separator: ",")
    }
}
