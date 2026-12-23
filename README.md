# login

Logging people in: factors, step-up, pending second factors, email codes and their store.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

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

- `Login.Code.Store.Laws` (enum)
- `Login.Code.Store.Laws.Make` (typealias)

## Operations

### `Login.Code.Store`

- `issue(_:to:at:)`
- `redeem(_:for:at:)`
- `forget(_:)`

## Laws

- `Login.Code.Store.Laws.apart(_:)`
- `Login.Code.Store.Laws.attempt(_:)`
- `Login.Code.Store.Laws.caseless(_:)`
- `Login.Code.Store.Laws.expiry(_:)`
- `Login.Code.Store.Laws.failures(_:)`
- `Login.Code.Store.Laws.forgetting(_:)`
- `Login.Code.Store.Laws.gap(_:)`
- `Login.Code.Store.Laws.once(_:)`
- `Login.Code.Store.Laws.replacement(_:)`
- `Login.Code.Store.Laws.window(_:)`
