public import Byte
import IETF_RFC_2104
public import IETF_RFC_8017
public import IETF_RFC_8032
public import NIST_FIPS_186

extension IETF.RFC.`9421` {

    public struct Verifier {

        public let algorithm: Algorithm?

        let function: (_ signature: [Byte], _ base: [Byte]) -> Bool

        public init(
            _ algorithm: Algorithm?,
            by function: @escaping (_ signature: [Byte], _ base: [Byte]) -> Bool
        ) {
            self.algorithm = algorithm
            self.function = function
        }
    }
}

extension IETF.RFC.`9421`.Verifier {

    public init(secret: [Byte]) {
        let secret = secret.map(\.bitPattern)
        let hmac = IETF.RFC.`2104`.HMAC(.sha256)
        self.init(.hmacSHA256) { signature, base in
            signature.count == hmac.hash.outputLength
                && hmac.verify(signature.map(\.bitPattern), for: base.map(\.bitPattern), key: secret)
        }
    }

    public init(_ key: IETF.RFC.`8032`.Ed25519.PublicKey) {
        self.init(.ed25519) { signature, base in
            key.isValidSignature(signature.map(\.bitPattern), for: base.map(\.bitPattern))
        }
    }

    public init(_ key: NIST.FIPS.`186`.ECDSA.P256.PublicKey) {
        self.init(.ecdsaP256SHA256) { signature, base in
            do throws(NIST.FIPS.`186`.ECDSA.P256.Error) {
                return key.isValidSignature(
                    try .init(rawRepresentation: signature.map(\.bitPattern)),
                    for: base.map(\.bitPattern)
                )
            } catch {
                return false
            }
        }
    }

    public init(_ key: NIST.FIPS.`186`.ECDSA.P384.PublicKey) {
        self.init(.ecdsaP384SHA384) { signature, base in
            do throws(NIST.FIPS.`186`.ECDSA.P384.Error) {
                return key.isValidSignature(
                    try .init(rawRepresentation: signature.map(\.bitPattern)),
                    for: base.map(\.bitPattern)
                )
            } catch {
                return false
            }
        }
    }

    public init(
        _ algorithm: IETF.RFC.`9421`.Algorithm,
        key: IETF.RFC.`8017`.Key
    ) throws(IETF.RFC.`9421`.Error) {
        switch algorithm {
        case .rsaPSSSHA512:
            self.init(algorithm) { signature, base in
                IETF.RFC.`8017`.RSASSA.PSS(.sha512).verify(signature.map(\.bitPattern), for: base.map(\.bitPattern), key: key)
            }

        case .rsaPKCS1SHA256:
            self.init(algorithm) { signature, base in
                IETF.RFC.`8017`.RSASSA.PKCS1(.sha256).verify(signature.map(\.bitPattern), for: base.map(\.bitPattern), key: key)
            }

        default: throw .unsupported(algorithm)
        }
    }
}
