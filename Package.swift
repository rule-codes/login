// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "login",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Login", targets: ["Login"]),
        .library(name: "Login Authenticator", targets: ["Login Authenticator"]),
        .library(name: "Login Passkey", targets: ["Login Passkey"]),
        .library(name: "Login Provider", targets: ["Login Provider"]),
        .library(name: "Login Store", targets: ["Login Store"]),
        .library(name: "Login Test Support", targets: ["Login Test Support"]),
    ],
    traits: [
        .trait(name: "Authenticator", description: "Login Authenticator: the authenticator app, on RFC 6238 and the Key Uri Format"),
        .trait(name: "Passkey", description: "Login Passkey: passkeys and their store, on W3C WebAuthn"),
        .trait(name: "Provider", description: "Login Provider: signing in through an OAuth 2.0 provider"),
        .trait(
            name: "Store",
            description: "Login Store: the code, session and passkey stores over any ISO 9075 database, with their tables",
            enabledTraits: ["Passkey"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/email", branch: "main"),
        .package(url: "https://github.com/rule-codes/google-key-uri-format", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6238", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-6749", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-9075-3", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/nist-fips-180", branch: "main"),
        .package(url: "https://github.com/rule-codes/nist-sp-800-63b", branch: "main"),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
        .package(url: "https://github.com/rule-codes/secret", branch: "main"),
        .package(url: "https://github.com/rule-codes/sql", branch: "main", traits: ["NIST_FIPS_180", "Interface"]),
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main", traits: ["SQL"]),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-webauthn", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Login",
            dependencies: [
                .product(name: "Product Macro", package: "product"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Email", package: "email"),
                .product(name: "Email Account", package: "email"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "Interface", package: "interface"),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
                .product(name: "NIST SP 800-63B", package: "nist-sp-800-63b"),
                .product(name: "Secret", package: "secret"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Login Authenticator",
            dependencies: [
                .target(name: "Login"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Authenticator"])),
                .product(name: "Google Key Uri Format", package: "google-key-uri-format", condition: .when(traits: ["Authenticator"])),
                .product(name: "IETF RFC 6238", package: "ietf-rfc-6238", condition: .when(traits: ["Authenticator"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Authenticator"])),
            ]
        ),
        .target(
            name: "Login Passkey",
            dependencies: [
                .target(name: "Login"),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Email Account", package: "email"),
                .product(name: "Interface", package: "interface"),
                .product(name: "NIST FIPS 180", package: "nist-fips-180"),
                .product(name: "Secret", package: "secret"),
                .product(name: "Time", package: "time"),
                .product(name: "W3C WebAuthn", package: "w3c-webauthn"),
            ]
        ),
        .target(
            name: "Login Provider",
            dependencies: [
                .target(name: "Login"),
                .product(name: "Product Macro", package: "product", condition: .when(traits: ["Provider"])),
                .product(name: "Email", package: "email", condition: .when(traits: ["Provider"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Provider"])),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749", condition: .when(traits: ["Provider"])),
            ]
        ),
        .target(
            name: "Login Store",
            dependencies: [
                .target(name: "Login"),
                .target(name: "Login Passkey"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Store"])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(traits: ["Store"])),
                .product(name: "Email Account", package: "email", condition: .when(traits: ["Store"])),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648", condition: .when(traits: ["Store"])),
                .product(name: "ISO 9075-3", package: "iso-9075-3", condition: .when(traits: ["Store"])),
                .product(name: "NIST FIPS 180", package: "nist-fips-180", condition: .when(traits: ["Store"])),
                .product(name: "SQL", package: "sql", condition: .when(traits: ["Store"])),
                .product(name: "SQL Interface", package: "sql", condition: .when(traits: ["Store"])),
                .product(name: "SQL Macros", package: "sql", condition: .when(traits: ["Store"])),
                .product(name: "Secret", package: "secret", condition: .when(traits: ["Store"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["Store"])),
                .product(name: "W3C WebAuthn", package: "w3c-webauthn", condition: .when(traits: ["Store"])),
            ]
        ),
        .target(
            name: "Login Test Support",
            dependencies: [
                .target(name: "Login"),
                .target(name: "Login Passkey"),
                .product(name: "Byte Test Support", package: "byte"),
            ]
        ),
        .testTarget(
            name: "Login Tests",
            dependencies: [
                .target(name: "Login"),
                .target(name: "Login Authenticator"),
                .target(name: "Login Passkey"),
                .target(name: "Login Provider"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Email Account", package: "email", condition: .when(traits: ["Passkey"])),
                .product(name: "W3C WebAuthn", package: "w3c-webauthn", condition: .when(traits: ["Passkey"])),
                .product(name: "Google Key Uri Format", package: "google-key-uri-format", condition: .when(traits: ["Authenticator"])),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986", condition: .when(traits: ["Provider"])),
                .product(name: "IETF RFC 6749", package: "ietf-rfc-6749", condition: .when(traits: ["Provider"])),
                .product(name: "Random", package: "random"),
            ]
        ),
        .testTarget(
            name: "Login Store Tests",
            dependencies: [
                .target(name: "Login"),
                .target(name: "Login Passkey"),
                .target(name: "Login Store"),
                .target(name: "Login Test Support"),
                .product(name: "Email Account", package: "email", condition: .when(traits: ["Store"])),
                .product(name: "ISO 9075-3", package: "iso-9075-3", condition: .when(traits: ["Store"])),
                .product(name: "SQL", package: "sql", condition: .when(traits: ["Store"])),
                .product(name: "SQL Migrations", package: "sql", condition: .when(traits: ["Store"])),
                .product(name: "SQLite", package: "sqlite", condition: .when(traits: ["Store"])),
                .product(name: "SQLite SQL", package: "sqlite", condition: .when(traits: ["Store"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Store"])),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
