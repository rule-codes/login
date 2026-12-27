extension Login {
    public struct Code: Hashable, Sendable {
        public let text: String

        package init(text: String) {
            self.text = text
        }
    }
}
