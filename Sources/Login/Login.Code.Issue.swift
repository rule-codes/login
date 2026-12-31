extension Login.Code {
    @frozen public enum Issue: Hashable {
        case issued
        case wait(Duration)
        case limited
    }
}
