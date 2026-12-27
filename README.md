# ietf-rfc-9421

An independent implementation of IETF RFC 9421. Not affiliated with, endorsed by or certified by the IETF.

RFC 9421: HTTP Message Signatures.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9421", branch: "main")`
- `.product(name: "IETF RFC 9421", package: "ietf-rfc-9421")`

## Products

- `IETF RFC 9421` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Left out

- `Accept-Signature` (section 5): the field with which one side asks the other for a signature. No package of rule.codes asks for one yet.
- Signing with `ecdsa-p384-sha384`: `nist-fips-186` has no private key of P-384. Such a signature is verified, and a key held elsewhere signs through `Signer(.ecdsaP384SHA384) { base in … }`.
- The names of JSON Web Signature algorithms (section 3.3.7): the RFC gives them no `alg` value. A signer or a verifier with no algorithm name carries them.
