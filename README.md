# ietf-rfc-9421

An independent implementation of IETF RFC 9421. Not affiliated with, endorsed by or certified by the IETF.

RFC 9421: HTTP Message Signatures.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9421", branch: "main")`
- `.product(name: "IETF RFC 9421", package: "ietf-rfc-9421")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9421` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9421

- `IETF.RFC.9421` (enum)
- `IETF.RFC.9421.Algorithm` (struct)
- `IETF.RFC.9421.Base` (struct)
- `IETF.RFC.9421.Component` (struct)
- `IETF.RFC.9421.Component.Defect` (enum)
- `IETF.RFC.9421.Context` (struct)
- `IETF.RFC.9421.Context.Structure` (enum)
- `IETF.RFC.9421.Error` (enum)
- `IETF.RFC.9421.Parameters` (struct)
- `IETF.RFC.9421.Requirements` (struct)
- `IETF.RFC.9421.Signature` (struct)
- `IETF.RFC.9421.Signatures` (struct)
- `IETF.RFC.9421.Signer` (struct)
- `IETF.RFC.9421.Verifier` (struct)

## Left out

- Section 5: not done yet, [rule-codes/Issues#465](https://github.com/rule-codes/Issues/issues/465)
- Signing with `ecdsa-p384-sha384`: not done yet, [rule-codes/Issues#466](https://github.com/rule-codes/Issues/issues/466)
- The names of JSON Web Signature algorithms (section 3.3.7): the RFC gives them no `alg` value. A signer or a verifier with no algorithm name carries them.

## Notice

The notices of third-party material are in [NOTICE.md](NOTICE.md).
