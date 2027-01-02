import Byte
import IETF_RFC_8017
import IETF_RFC_9110
import IETF_RFC_9421
import IETF_RFC_9651
import NIST_FIPS_186
import Testing
import Time

@Suite struct `IETF.RFC.9421.Signature Tests` {

    static let now = Time.Instant(secondsSinceUnixEpoch: 1_618_884_500)

    static func signature(_ example: Example) throws -> IETF.RFC.`9421`.Signature {
        try #require(try IETF.RFC.`9421`.Signatures(example.headers())[.init(example.label)])
    }

    @Test(arguments: Example.all)
    func `each signature of the RFC verifies over its printed base`(example: Example) throws {
        let signature = try Self.signature(example)
        let context = try example.context()
        if let base = example.base {
            #expect(try IETF.RFC.`9421`.Base(signature.parameters, in: context).text == base)
        }
        try signature.verify(context, by: Keys.verifier(signature.parameters.keyid), at: Self.now)
    }

    @Test(arguments: Example.broken)
    func `a covered part that was changed breaks the signature`(example: Example) throws {
        let signature = try Self.signature(example)
        #expect(throws: IETF.RFC.`9421`.Error.invalid) {
            try signature.verify(example.context(), by: Keys.verifier(signature.parameters.keyid), at: Self.now)
        }
    }

    @Test(arguments: Example.all)
    func `what each key signs, its public part verifies`(example: Example) throws {
        let given = try Self.signature(example)
        let context = try example.context()
        let signer = try Keys.signer(given.parameters.keyid)
        let made = try IETF.RFC.`9421`.Signature(given.parameters, by: signer, of: context)
        try made.verify(context, by: Keys.verifier(given.parameters.keyid), at: Self.now)
        switch signer.algorithm {
        case .hmacSHA256, .ed25519, .rsaPKCS1SHA256: #expect(made == given)
        default: #expect(made.bytes.count == given.bytes.count)
        }
    }

    @Test
    func `a request is signed in one step, and the fields it gets are those of B 2 6`() throws {
        var request = try Example.request(Example.request)
        let parameters = try IETF.RFC.`9421`.Parameters(
            [
                .field(.date), .method, .path, .authority, .field(.contentType), .field(.contentLength),
            ],
            created: .init(secondsSinceUnixEpoch: 1_618_884_473),
            keyid: "test-key-ed25519"
        )
        try request.sign(parameters, label: .init("sig-b26"), by: Keys.signer("test-key-ed25519"))
        let example = try #require(Example.all.first { $0.label == "sig-b26" })
        #expect(try request.headers == example.headers())
        #expect(throws: IETF.RFC.`9421`.Error.label(try .init("sig-b26"))) {
            try request.sign(parameters, label: .init("sig-b26"), by: Keys.signer("test-key-ed25519"))
        }
        try request.sign(parameters, label: .init("second"), by: Keys.signer(nil))
        #expect(try IETF.RFC.`9421`.Signatures(request.headers).labels.map(\.text) == ["sig-b26", "second"])
    }

    @Test
    func `a P-384 private key signs with ecdsa-p384-sha384, and its public key verifies`() throws {
        let key = try NIST.FIPS.`186`.ECDSA.P384.PrivateKey(rawRepresentation: [UInt8](repeating: 0x42, count: 48))
        let context = try IETF.RFC.`9421`.Context(Example.request(Example.request))
        let parameters = try IETF.RFC.`9421`.Parameters([.method], created: Self.now, algorithm: .ecdsaP384SHA384)
        let signature = try IETF.RFC.`9421`.Signature(parameters, by: .init(key), of: context)
        #expect(signature.bytes.count == 96)
        try signature.verify(context, by: .init(key.publicKey), at: Self.now)
    }

    @Test
    func `the algorithm that a signature names must be that of the key`() throws {
        let context = try IETF.RFC.`9421`.Context(Example.request(Example.request))
        let parameters = try IETF.RFC.`9421`.Parameters([.method], created: nil, algorithm: .hmacSHA256)
        let mismatch = IETF.RFC.`9421`.Error.algorithm(named: .hmacSHA256, key: .ed25519)
        #expect(throws: mismatch) {
            try IETF.RFC.`9421`.Signature(parameters, by: Keys.signer("test-key-ed25519"), of: context)
        }
        let signature = try IETF.RFC.`9421`.Signature(parameters, by: Keys.signer(nil), of: context)
        try signature.verify(context, by: Keys.verifier(nil), at: Self.now)
        #expect(throws: mismatch) { try signature.verify(context, by: Keys.verifier("test-key-ed25519"), at: Self.now) }
        #expect(throws: IETF.RFC.`9421`.Error.algorithm(named: .hmacSHA256, key: nil)) {
            try signature.verify(context, by: .init(nil) { _, _ in true }, at: Self.now)
        }
    }

    @Test
    func `a shortened code or signature does not verify`() throws {
        for keyid in ["test-shared-secret", "test-key-ecc-p256", "test-key-ed25519", "test-key-rsa", "test-key-rsa-pss"] {
            let context = try IETF.RFC.`9421`.Context(Example.request(Example.request))
            let parameters = try IETF.RFC.`9421`.Parameters([.method], created: Self.now)
            let signature = try IETF.RFC.`9421`.Signature(parameters, by: Keys.signer(keyid), of: context)
            let short = IETF.RFC.`9421`.Signature(Array(signature.bytes.dropLast(8)), parameters: parameters)
            #expect(throws: IETF.RFC.`9421`.Error.invalid) { try short.verify(context, by: Keys.verifier(keyid), at: Self.now) }
        }
    }

    @Test
    func `a key that gives nothing gives no signature, and RSA takes its two algorithms alone`() throws {
        let context = try IETF.RFC.`9421`.Context(Example.request(Example.request))
        let parameters = try IETF.RFC.`9421`.Parameters([.method], created: Self.now)
        #expect(throws: IETF.RFC.`9421`.Error.unsigned) {
            try IETF.RFC.`9421`.Signature(parameters, by: .init(nil) { _ in nil }, of: context)
        }
        let key = try Keys.rsaKey(Keys.rsa)
        #expect(throws: IETF.RFC.`9421`.Error.unsupported(.ed25519)) { try IETF.RFC.`9421`.Signer(.ed25519, key: key) }
        #expect(throws: IETF.RFC.`9421`.Error.unsupported(.hmacSHA256)) { try IETF.RFC.`9421`.Verifier(.hmacSHA256, key: key.publicKey) }
    }

    @Test
    func `a signature that OpenSSL made on P-384 verifies`() throws {
        let key = try NIST.FIPS.`186`.ECDSA.P384.PublicKey(
            x: Keys.bytes("wsO-T-K3omHoVSNJ-n_wA8DKCmlIU9sHOogM6NM7eDZGuKU8OP0MfHe9MvTXhPoN"),
            y: Keys.bytes("aLP5QiHs0G8TMm9bS5sW2X8ff12qhZc46jtflv-RSs0oD-ZljGG8oiZ5jHcJ5jcG")
        )
        let bytes = try Keys.bytes(
            """
            VDrZ5bX5r7RkQYJZrnHm6gnZb66nxFoFg-f9IzcaYxVxQda6Y6zcx3xvOZXh1akn\
            iB8EIU5o30hxGfIPVdUkQv3E5j-h68Sudbsn7EBLr-4J05XIBlP04SkKciFDU0rl
            """
        )
        let context = try IETF.RFC.`9421`.Context(Example.request(Example.request))
        let parameters = try IETF.RFC.`9421`.Parameters([.method], created: nil, algorithm: .ecdsaP384SHA384)
        let signature = IETF.RFC.`9421`.Signature(bytes.map(Byte.init(bitPattern:)), parameters: parameters)
        try signature.verify(context, by: .init(key), at: Self.now)
        for changed in [Array(signature.bytes.dropLast()), Array(signature.bytes.reversed())] {
            #expect(throws: IETF.RFC.`9421`.Error.invalid) {
                try IETF.RFC.`9421`.Signature(changed, parameters: parameters).verify(context, by: .init(key), at: Self.now)
            }
        }
    }
}
