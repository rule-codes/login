# login

Use this package on a server that logs people in with one or more factors: which factors it accepts, a pending login between the first and second factor, step-up for a sensitive action, recovery codes, an authenticator app, passkey challenges, codes sent by email and their store, and the values of an OAuth 2.0 provider.

Class: composition.

## Install

- `.package(url: "https://github.com/rule-codes/login", branch: "main")`
- `.product(name: "Login", package: "login")`
- `.product(name: "Login Store", package: "login")`
- `.product(name: "Login Test Support", package: "login")`

## Products

- `Login` (library)
- `Login Store` (library)
- `Login Test Support` (library)

## Traits

- `Store`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Login

- `Login` (enum)
- `Login.Authenticator` (enum)
- `Login.Authenticator.App` (struct)
- `Login.Code` (struct)
- `Login.Code.Issue` (enum)
- `Login.Code.Policy` (struct)
- `Login.Code.Policy.Window` (struct)
- `Login.Code.Redemption` (enum)
- `Login.Code.Store` (struct)
- `Login.Code.Store.Failure` (enum)
- `Login.Code.Store.Interface` (protocol)
- `Login.Factor` (enum)
- `Login.Grant` (struct)
- `Login.Passkey` (enum)
- `Login.Passkey.Challenge` (struct)
- `Login.Passkey.Challenge.Error` (enum)
- `Login.Passkey.Policy` (enum)
- `Login.Pending` (struct)
- `Login.Pending.Error` (enum)
- `Login.Proof` (struct)
- `Login.Provider` (struct)
- `Login.Provider.Credentials` (enum)
- `Login.Provider.Endpoint` (struct)
- `Login.Provider.Exchange` (struct)
- `Login.Provider.PKCE` (enum)
- `Login.Provider.Profile` (struct)
- `Login.Provider.Subject` (struct)
- `Login.Reauthentication` (struct)
- `Login.Recovery` (enum)
- `Login.Recovery.Codes` (struct)
- `Login.Requirement` (enum)

### Login_Test_Support

- `Login.Code.Store.Call` (typealias)
- `Login.Code.Store.Coproduct` (enum)
- `Login.Code.Store.Coproduct.Cases` (struct)
- `Login.Code.Store.Coproduct.Eliminator` (struct)
- `Login.Code.Store.Coproduct.Embedding` (typealias)
- `Login.Code.Store.Coproduct.Folds` (struct)
- `Login.Code.Store.Coproduct.Owner` (typealias)
- `Login.Code.Store.Coproduct.Prisms` (struct)
- `Login.Code.Store.Embedding` (struct)
- `Login.Code.Store.Embedding.Forget` (struct)
- `Login.Code.Store.Embedding.Issue` (struct)
- `Login.Code.Store.Embedding.Redeem` (struct)
- `Login.Code.Store.Forget` (enum)
- `Login.Code.Store.Forget.Application` (typealias)
- `Login.Code.Store.Forget.Call` (typealias)
- `Login.Code.Store.Forget.Failure` (typealias)
- `Login.Code.Store.Forget.Function` (typealias)
- `Login.Code.Store.Forget.Input` (struct)
- `Login.Code.Store.Forget.Input.Parameters` (typealias)
- `Login.Code.Store.Forget.Output` (typealias)
- `Login.Code.Store.Forget.Owner` (typealias)
- `Login.Code.Store.Forget.Returned` (typealias)
- `Login.Code.Store.Issue` (enum)
- `Login.Code.Store.Issue.Application` (typealias)
- `Login.Code.Store.Issue.Call` (typealias)
- `Login.Code.Store.Issue.Failure` (typealias)
- `Login.Code.Store.Issue.Function` (typealias)
- `Login.Code.Store.Issue.Input` (struct)
- `Login.Code.Store.Issue.Input.Parameters` (typealias)
- `Login.Code.Store.Issue.Output` (typealias)
- `Login.Code.Store.Issue.Owner` (typealias)
- `Login.Code.Store.Issue.Returned` (typealias)
- `Login.Code.Store.Model` (protocol)
- `Login.Code.Store.Redeem` (enum)
- `Login.Code.Store.Redeem.Application` (typealias)
- `Login.Code.Store.Redeem.Call` (typealias)
- `Login.Code.Store.Redeem.Failure` (typealias)
- `Login.Code.Store.Redeem.Function` (typealias)
- `Login.Code.Store.Redeem.Input` (struct)
- `Login.Code.Store.Redeem.Input.Parameters` (typealias)
- `Login.Code.Store.Redeem.Output` (typealias)
- `Login.Code.Store.Redeem.Owner` (typealias)
- `Login.Code.Store.Redeem.Returned` (typealias)
- `Login.Code.Store.Structure` (enum)
- `Login.Code.Store.Structure.Members` (typealias)
- `Login.Code.Store.Structure.Operations` (typealias)
- `Login.Code.Store.Structure.Owner` (typealias)

## Operations

### `Login.Code.Store`

- `forget(_:)`
- `issue(_:to:at:)`
- `redeem(_:for:at:)`

## Laws

- `Login.Code.Store.Laws.apart(_:)`
- `Login.Code.Store.Laws.attempt(_:)`
- `Login.Code.Store.Laws.caseless(_:)`
- `Login.Code.Store.Laws.expiry(_:)`
- `Login.Code.Store.Laws.forgetting(_:)`
- `Login.Code.Store.Laws.gap(_:)`
- `Login.Code.Store.Laws.once(_:)`
- `Login.Code.Store.Laws.replacement(_:)`
- `Login.Code.Store.Laws.window(_:)`
- `Login.Code.Store.Laws.addressIgnoresCase(_:)`
- `Login.Code.Store.Laws.addressesAreApart(_:)`
- `Login.Code.Store.Laws.expiredCodeIsRefused(_:)`
- `Login.Code.Store.Laws.laterRequestReplacesTheCode(_:)`
- `Login.Code.Store.Laws.redeemsOnce(_:)`
- `Login.Code.Store.Laws.secondRequestWithinGapWaits(_:)`
- `Login.Code.Store.Laws.windowLimitsRequests(_:)`
- `Login.Code.Store.Laws.wrongCodeSpendsAnAttempt(_:)`
- A factor is an email code, a provider, a passkey, an authenticator app or a recovery code. A passkey, an authenticator app and a recovery code are second factors; they are NIST SP 800-63B's multi-factor cryptographic, single-factor OTP and look-up secret. An email code and a provider are not 800-63B authenticators.
- A first factor that needs a second gives a `Login.Pending`, never a session. It lasts five minutes, allows five failed attempts, is tied to the browser that began it by a second `Secret`, and only a second factor completes it.
- `Login.Requirement.passkey` is met only by a passkey; `.secondFactor` by a passkey, or by a first factor together with a second; `.oneFactor` by any factor. `after(_:holding:passkey:trusting:)` says what a login that began with a factor needs.
- A grant is fresh for five minutes after a second factor. A step-up takes the passkey if the account holds one, else the authenticator app, and a recovery code always; under `.required`, the passkey alone.
- An authenticator app is RFC 6238 with SHA-1, 6 digits and 30-second steps, accepts one step either side, and refuses a step not after the last one accepted. Its key is written in Google's Key Uri Format.
- A passkey challenge lasts five minutes.
- A provider is the values of an OAuth 2.0 authorization code login: endpoints, scope, how the client authenticates, and whether PKCE is required. Reading a vendor's profile is that vendor's interface.
