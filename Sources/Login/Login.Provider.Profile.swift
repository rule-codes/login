public import Email
public import IETF_RFC_3986

extension Login.Provider {
    public struct Profile: Hashable, Sendable {
        public let provider: String
        public let subject: Subject
        public let name: String?
        public let username: String?
        public let email: Email.Address?
        public let picture: IETF.RFC.`3986`.URI?

        public init(
            provider: String,
            subject: Subject,
            name: String? = nil,
            username: String? = nil,
            email: Email.Address? = nil,
            picture: IETF.RFC.`3986`.URI? = nil
        ) {
            self.provider = provider
            self.subject = subject
            self.name = name
            self.username = username
            self.email = email
            self.picture = picture
        }
    }
}
