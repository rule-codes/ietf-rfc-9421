extension IETF.RFC.`9421` {

    @frozen public struct Algorithm: Hashable, RawRepresentable {

        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9421`.Algorithm {

    public static let rsaPSSSHA512 = Self(rawValue: "rsa-pss-sha512")

    public static let rsaPKCS1SHA256 = Self(rawValue: "rsa-v1_5-sha256")

    public static let hmacSHA256 = Self(rawValue: "hmac-sha256")

    public static let ecdsaP256SHA256 = Self(rawValue: "ecdsa-p256-sha256")

    public static let ecdsaP384SHA384 = Self(rawValue: "ecdsa-p384-sha384")

    public static let ed25519 = Self(rawValue: "ed25519")
}

extension IETF.RFC.`9421`.Algorithm: CustomStringConvertible {

    public var description: String { rawValue }
}
