extension Login.Code {
    @frozen public enum Redemption: Hashable, Sendable {
        case redeemed
        case refused
    }
}
