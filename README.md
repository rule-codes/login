# login

Logging people in: factors, step-up, pending second factors, email codes and their store.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/login", branch: "main")`
- `.product(name: "Login", package: "login")`
- `.product(name: "Login Authenticator", package: "login")`, which needs `traits: ["Authenticator"]` on the `.package` line
- `.product(name: "Login Passkey", package: "login")`, which needs `traits: ["Passkey"]` on the `.package` line
- `.product(name: "Login Provider", package: "login")`, which needs `traits: ["Provider"]` on the `.package` line
- `.product(name: "Login Store", package: "login")`, which needs `traits: ["Store"]` on the `.package` line
- `.product(name: "Login Test Support", package: "login")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Login` (library)
- `Login Authenticator` (library)
- `Login Passkey` (library)
- `Login Provider` (library)
- `Login Store` (library)
- `Login Test Support` (library)

## Traits

- `Authenticator`
- `Passkey`
- `Provider`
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
- `Login.Code` (struct)
- `Login.Code.Alphabet` (struct)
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
- `Login.Passkey.Policy` (enum)
- `Login.Pending` (struct)
- `Login.Pending.Error` (enum)
- `Login.Proof` (struct)
- `Login.Reauthentication` (struct)
- `Login.Recovery` (enum)
- `Login.Recovery.Codes` (struct)
- `Login.Requirement` (enum)
- `Login.Session` (struct)
- `Login.Session.Entry` (struct)
- `Login.Session.Store` (struct)
- `Login.Session.Store.Failure` (enum)
- `Login.Session.Store.Interface` (protocol)

### Login_Authenticator

- `Login.Authenticator` (enum)
- `Login.Authenticator.App` (struct)

### Login_Passkey

- `Login.Passkey.Assertion` (struct)
- `Login.Passkey.Attestation` (struct)
- `Login.Passkey.Backup` (struct)
- `Login.Passkey.Challenge` (struct)
- `Login.Passkey.Challenge.Error` (enum)
- `Login.Passkey.Entry` (struct)
- `Login.Passkey.Store` (struct)
- `Login.Passkey.Store.Failure` (enum)
- `Login.Passkey.Store.Interface` (protocol)

### Login_Provider

- `Login.Provider` (struct)
- `Login.Provider.Credentials` (enum)
- `Login.Provider.Endpoint` (struct)
- `Login.Provider.Exchange` (struct)
- `Login.Provider.Name` (struct)
- `Login.Provider.PKCE` (enum)
- `Login.Provider.Profile` (struct)
- `Login.Provider.Subject` (struct)

### Login_Store

- `Login.Code.Store.Context` (typealias)

### Login_Test_Support

- `Login.Code.Store.Laws` (enum)
- `Login.Code.Store.Laws.Make` (typealias)
- `Login.Passkey.Store.Laws` (enum)
- `Login.Passkey.Store.Laws.Make` (typealias)
- `Login.Session.Store.Laws` (enum)
- `Login.Session.Store.Laws.Make` (typealias)

## Operations

### `Login.Code.Store`

- `issue(_:to:at:)`
- `redeem(_:for:at:)`
- `forget(_:)`

### `Login.Passkey.Store`

- `challenge(_:for:browser:at:)`
- `register(_:for:relyingParty:names:at:)`
- `verify(_:for:handle:browser:relyingParty:at:)`
- `list(_:limit:)`
- `find(_:for:)`
- `owner(_:)`
- `rename(_:for:to:)`
- `remove(_:for:)`
- `forget(_:)`

### `Login.Session.Store`

- `open(_:for:proofs:browser:agent:at:)`
- `copy(_:to:browser:agent:at:)`
- `find(_:at:)`
- `touch(_:at:)`
- `fail(_:)`
- `prove(_:with:)`
- `spend(_:factor:at:)`
- `end(_:)`
- `list(_:at:limit:)`
- `close(_:for:keeping:)`
- `sweep(_:keeping:)`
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
- `Login.Passkey.Store.Laws.forgetting(_:)`
- `Login.Passkey.Store.Laws.refusal(_:)`
- `Login.Passkey.Store.Laws.registration(_:)`
- `Login.Passkey.Store.Laws.removal(_:)`
- `Login.Passkey.Store.Laws.renaming(_:)`
- `Login.Passkey.Store.Laws.signing(_:)`
- `Login.Session.Store.Laws.closing(_:)`
- `Login.Session.Store.Laws.copying(_:)`
- `Login.Session.Store.Laws.ending(_:)`
- `Login.Session.Store.Laws.failures(_:)`
- `Login.Session.Store.Laws.forgetting(_:)`
- `Login.Session.Store.Laws.lifetime(_:)`
- `Login.Session.Store.Laws.listing(_:)`
- `Login.Session.Store.Laws.overlapping(_:)`
- `Login.Session.Store.Laws.proving(_:)`
- `Login.Session.Store.Laws.spending(_:)`
- `Login.Session.Store.Laws.sweeping(_:)`
- `Login.Session.Store.Laws.touching(_:)`
