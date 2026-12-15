extension Login.Code {
    @frozen public enum Issue: Hashable, Sendable {
        case issued
        case wait(Duration)
        case limited
    }
}
