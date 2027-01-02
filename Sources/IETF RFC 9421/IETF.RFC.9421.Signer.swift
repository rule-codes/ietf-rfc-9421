public import Byte
import IETF_RFC_2104
public import IETF_RFC_8017
public import IETF_RFC_8032
public import NIST_FIPS_186

extension IETF.RFC.`9421` {

    public struct Signer {

        public let algorithm: Algorithm?

        let function: (_ base: [Byte]) -> [Byte]?

        public init(
            _ algorithm: Algorithm?,
            by function: @escaping (_ base: [Byte]) -> [Byte]?
        ) {
            self.algorithm = algorithm
            self.function = function
        }
    }
}

extension IETF.RFC.`9421`.Signer {

    public init(secret: [Byte]) {
        let secret = secret.map(\.bitPattern)
        self.init(.hmacSHA256) { base in
            IETF.RFC.`2104`.HMAC(.sha256).code(for: base.map(\.bitPattern), key: secret).map(Byte.init(bitPattern:))
        }
    }

    public init(_ key: IETF.RFC.`8032`.Ed25519.PrivateKey) {
        self.init(.ed25519) { base in
            key.signature(for: base.map(\.bitPattern)).rawRepresentation.map(Byte.init(bitPattern:))
        }
    }

    public init(_ key: NIST.FIPS.`186`.ECDSA.P256.PrivateKey) {
        self.init(.ecdsaP256SHA256) { base in
            key.signature(for: base.map(\.bitPattern)).rawRepresentation.map(Byte.init(bitPattern:))
        }
    }

    public init(_ key: NIST.FIPS.`186`.ECDSA.P384.PrivateKey) {
        self.init(.ecdsaP384SHA384) { base in
            key.signature(for: base.map(\.bitPattern)).rawRepresentation.map(Byte.init(bitPattern:))
        }
    }

    public init(
        _ algorithm: IETF.RFC.`9421`.Algorithm,
        key: IETF.RFC.`8017`.PrivateKey
    ) throws(IETF.RFC.`9421`.Error) {
        switch algorithm {
        case .rsaPSSSHA512:
            self.init(algorithm) { base in
                IETF.RFC.`8017`.RSASSA.PSS(.sha512).sign(base.map(\.bitPattern), key: key)?.map(Byte.init(bitPattern:))
            }

        case .rsaPKCS1SHA256:
            self.init(algorithm) { base in
                IETF.RFC.`8017`.RSASSA.PKCS1(.sha256).sign(base.map(\.bitPattern), key: key)?.map(Byte.init(bitPattern:))
            }

        default: throw .unsupported(algorithm)
        }
    }
}
