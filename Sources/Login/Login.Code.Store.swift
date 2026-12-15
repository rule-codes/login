public import Email
public import Interface
public import Time

extension Login.Code {
    @Interface(inputConformances: ["Swift.Hashable", "Swift.Sendable"])
    public struct Store: Store.Interface, Sendable {
        public protocol Interface {
            func issue(
                _ code: Login.Code,
                to address: Email.Address,
                at moment: Time.Instant
            ) async throws(Login.Code.Store.Failure) -> Login.Code.Issue

            func redeem(
                _ code: Login.Code,
                for address: Email.Address,
                at moment: Time.Instant
            ) async throws(Login.Code.Store.Failure) -> Login.Code.Redemption

            func forget(_ address: Email.Address) async throws(Login.Code.Store.Failure)
        }
    }
}
