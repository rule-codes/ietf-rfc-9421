import Byte
import IETF_RFC_4648
import IETF_RFC_8017
import IETF_RFC_8032
import IETF_RFC_9421
import NIST_FIPS_186
import Testing

enum Keys {

    static let rsa: [String: String] = [
        "n": """
        hAKYdtoeoy8zcAcR874L8cnZxKzAGwd7v36APp7Pv6Q2jdsPBRrwWEBnez6d0UDKDwGbc6nxfEXAy5mbhgajzrw3MOEt8uA5txSK\
        obBpKDeBLOsdJKFqMGmXCQvEG7YemcxDTRPxAleIAgYYRjTSd_QBwVW9OwNFhekro3RtlinV0a75jfZgkne_YiktSvLG34lw2zqX\
        BDTC5NHROUqGTlML4PlNZS5Ri2U4aCNx2rUPRcKIlE0PuKxI4T-HIaFpv8-rdV6eUgOrB2xeI1dSFFn_nnv5OoZJEIB-VmuKn3DC\
        UcCZSFlQPSXSfBDiUGhwOw76WuSSsf1D4b_vLoJ10w
        """,
        "e": "AQAB",
        "d": """
        b8lm5JZ2hUduLnq-OAKCSODeWQ7Uqs7eet2bqeuAD0_2po-PG4qhZoo7VwFCUTWlJan9wqdxiAPlbEQKkCdFRcbakbjN2TMJjMCH\
        WL5zfgvqhmgeyKsrqg1wSce97J1_Mkvn3fh6CbqnwNb6bVFDvTJS3i5FzRhKiv6rUsYm8ZAdF4XRaYkFkeuHPl7rc-ruUTSAjC4G\
        ovxIxoDJFe0r4kbFmkiZOr40e8RZYK7T1IKrSvzfxx5AjnlK_OZOTCq0L7wBPbMW-IxmQpFCjpI-yuoi3FlZG3LaLNrBMXQF_lLZ\
        UDHs77q3fAGxDWwum2hKBfdBuUQtjlqwjQlgXPsskQ
        """,
        "p": """
        sqeUJmqXE3LP8tYoIjMIAKiTm9o6psPlc8CrLI9CH0UbuaA2JCOMcCNq8SyYbTqgnWlB9ZfcAm_cFpA8tYci9m5vYK8HNxQr-8FS\
        3Qo8N9RJ8d0U5CswDzMYfRghAfUGwmlWj5hp1pQzAuhwbOXFtxKHVsMPhz1IBtF9Y8jvgqgYHLbmyiu1mw
        """,
        "q": """
        vSlgXQbvHzWmuUBFRHAejRh_naQTDV3GnH4lcRHuFBFZCSLn82xQS2_7xFOqfabqq17kNcvKfzdvWpGxxJ2cILAq0pZS6DmrZlvB\
        U4IkK2ZHCac_XfWVZFh-PrsH_EnVkDpfcYR_iw1F40C1q5w8R6WBHaew3SAp
        """,
        "dp": """
        aiodZsrWpi8HFfZfeRs8OS_0L5x6WBl3Y9btoZgsIeruc9uZ8NXTIdxaM6FdnyNEyOYA1VH94tDYR-xEt1br1ud_dkPslLV_Aac7\
        d7EaYc7cdkb7oC9t6sphVg0dqE0UTDlOwBxBYMtGmQbJsFzGpmjzVgKqWqJ3B947li2U7t63HXEvKprY2w
        """,
        "dq": """
        b0DzpSMb5p42dcQgOTU8Mr4S6JOEhRr_YjErMkpaXUEqvZ3jEB9HRmcRi5Gtt4NBiBMiY6V9br8a5gjEpiAQoIUcWokBMAYjEeur\
        U8M6JLBd3YaZVVjISaFmdtynwLFoQxCh6_EC1rSywwrfDpSwO29S9i8Xbaap
        """,
        "qi": """
        PkbARLOwU_LcZrQy9mmfcPoQlAuCyeu1Q9nH7PYSnbHTFzmiud4Hl8bIXU9a0_58blDoOl3PctF-b4rAEJYUpCODu5PFyN6uEFYR\
        g-YQwpjBMkXk8Eb39128ctARB40Lx8caDhRdTyaEedIG3cQDXSpAl9EOzXkzfx4bZxjAHU9mkMdJwOcMDQ
        """,
    ]

    static let pss: [String: String] = [
        "n": """
        r4tmm3r20Wd_PbqvP1s2-QEtvpuRaV8Yq40gjUR8y2Rjxa6dpG2GXHbPfvMs8ct-Lh1GH45x28Rw3Ry53mm-oAXjyQ86OnDkZ5N8\
        lYbggD4O3w6M6pAvLkhk95AndTrifbIFPNU8PPMO7OyrFAHqgDsznjPFmTOtCEcN2Z1FpWgchwuYLPL-Wokqltd11nqqzi-bJ9cv\
        SKADYdUAAN5WUtzdpiy6LbTgSxP7ociU4Tn0g5I6aDZJ7A8Lzo0KSyZYoA485mqcO0GVAdVw9lq4aOT9v6d-nb4bnNkQVklLQ3fV\
        AvJm-xdDOp9LCNCN48V2pnDOkFV6-U9nV5oyc6XI2w
        """,
        "e": "AQAB",
        "d": """
        lAfIqfpCYomVShfAKnwf2lD9I0wKjkHsCtZCif4kAlwQqqW6N-tIL3bdOR-VWf0Q1ZBIDtpO91UrG7pansyrPERbNrRJlPiYEyPT\
        HkCT1nD-l2isuiyGLNBNnFoKfBgA4KAbPJZQatFIV9Cn34JSHnpN5-2ehreGBYHtkwHFtlmzeF3yu5bqRcqOhx8lkYmBzDAEUFyy\
        XjknU5-WjAT9DzuG0MpOTkcU1EnjnIjyVBZLUB5Lxm8puyq8hH8B_E5LNC-1oc8j-tDy98UvRTTiYvZvs87cGCFxg0LijNhg7CE3\
        g9piNqB6DzMgA9MHSOwcElVtfKdYfo4H3OHZXsSmEQ
        """,
        "p": """
        5V-6ISI5yEaCFXm-fk1EM2xwAWekePVCAyvr9QbTlFOCZwt9WwjUjhtKRusi5Uq-IYZ_tq2WRE4As4b_FHEMtp2AER43IcvmXPqK\
        FBoUktVDS7dThIHrsnRi1U7dHqVdwiMEMe5jxKNgnsKLpnq-4NyhoS6OeWu1SFozG9J9xQk
        """,
        "q": """
        w-wIde17W5Y0Cphp3ZZ0uM8OUq1AkrV2IKauqYHaDxAT32EM4ci2MMER2nIUEo4g_42lW0zYouFFqONwv0-HyOsgPpdSqKRC5WLg\
        n0VXabjaNcy6KhNPXeJ0AgtqdiDwPeJ2_L_eKwNWQ43RfdQBUquAwSd7SEmmQ8sViqB628M
        """,
        "dp": """
        otDolkxtJ7Sk8gmRJqZCGx6GAvlGznWJfibXPv6xgUAl-G83dD84YgcNGnoeMxRzEekfDtT5LVMRPF4_AoucsqPqHDyOdfb-dlGB\
        YfOBVxj6w-xF5HE0lV_4J-HrI63Od9fTSn4lY5d1JjyCVJIcnBEAyiD6EUZbUBh23vDzRcE
        """,
        "dq": """
        iZE1S6CpqmBoQDxOsXGQmaeBdhoCqkDSJhEDuS_dLhBq88FQa0UkcE1QvOK3J2Q21VnfDqGBx7SH1hOFOj-cpz45kNluB832ztxD\
        vnHQ9AIA7h_HY_3VD6YPMNRVN4bfSYS3abdLR0Z7jsmInGJ9X0_fA0E2tkZIgXeas5EFU0M
        """,
        "qi": """
        jRAqfYi_tKCjhP9eM0N2XaRlNeoYCTx06GlSLD8d0zc4ZZuEePY10LMGWI6Y_JC0CvvvQYhNa9sAj4hFjIVLsWeTplVVUezGO1of\
        LW4kYWVpnMpHgAY1pRM4kyzo1p3MKYY8DE1BA4KqhSOfhdGs6Ov3Dfj0migZeE7Fu7yc7Fc
        """,
    ]

    static let p256 = "UpuF81l-kOxbjf7T4mNSv0r5tN67Gim7rnf6EFpcYDs"

    static let p256x = "qIVYZVLCrPZHGHjP17CTW0_-D9Lfw0EkjqF7xB4FivA"

    static let p256y = "Mc4nN9LTDOBhfoUeg8Ye9WedFRhnZXZJA12Qp0zZ6F0"

    static let ed25519 = "n4Ni-HpISpVObnQMW0wOhCKROaIKqKtW_2ZYb2p9KcU"

    static let ed25519x = "JrQLj5P_89iXES9-vFgrIy29clF9CC_oPPsw3c5D0bs"

    static let secret =
        "uzvJfB4u3N0Jy4T7NZ75MDVcr8zSTInedJtkgcu46YW4XByzNJjxBdtjUkdJPBtbmHhIDi6pcl8jsasjlTMtDQ=="
}

extension Keys {

    static func bytes(_ text: String?) throws -> [UInt8] {
        let text = try #require(text)
        return try #require(IETF.RFC.`4648`.Base64.URL.decode(text, strictness: .strict)).map(\.bitPattern)
    }

    static func sharedSecret() throws -> [Byte] {
        try #require(IETF.RFC.`4648`.Base64.decode(secret, strictness: .strict))
    }

    static func rsaKey(_ key: [String: String]) throws -> IETF.RFC.`8017`.PrivateKey {
        try #require(
            try IETF.RFC.`8017`.PrivateKey(
                modulus: bytes(key["n"]),
                publicExponent: bytes(key["e"]),
                privateExponent: bytes(key["d"]),
                prime1: bytes(key["p"]),
                prime2: bytes(key["q"]),
                exponent1: bytes(key["dp"]),
                exponent2: bytes(key["dq"]),
                coefficient: bytes(key["qi"])
            )
        )
    }

    static func signer(_ keyid: String?) throws -> IETF.RFC.`9421`.Signer {
        switch keyid {
        case "test-key-rsa": try .init(.rsaPKCS1SHA256, key: rsaKey(rsa))
        case "test-key-rsa-pss": try .init(.rsaPSSSHA512, key: rsaKey(pss))
        case "test-key-ecc-p256": .init(try NIST.FIPS.`186`.ECDSA.P256.PrivateKey(rawRepresentation: bytes(p256)))
        case "test-key-ed25519": .init(try IETF.RFC.`8032`.Ed25519.PrivateKey(rawRepresentation: bytes(ed25519)))
        default: .init(secret: try sharedSecret())
        }
    }

    static func verifier(_ keyid: String?) throws -> IETF.RFC.`9421`.Verifier {
        switch keyid {
        case "test-key-rsa": try .init(.rsaPKCS1SHA256, key: rsaKey(rsa).publicKey)
        case "test-key-rsa-pss": try .init(.rsaPSSSHA512, key: rsaKey(pss).publicKey)
        case "test-key-ecc-p256": .init(try NIST.FIPS.`186`.ECDSA.P256.PublicKey(x: bytes(p256x), y: bytes(p256y)))
        case "test-key-ed25519": .init(try IETF.RFC.`8032`.Ed25519.PublicKey(rawRepresentation: bytes(ed25519x)))
        default: .init(secret: try sharedSecret())
        }
    }
}
