import IETF_RFC_9110
import IETF_RFC_9421
import IETF_RFC_9651
import Testing
import Time

@Suite struct `IETF.RFC.9421.Parameters Tests` {

    static func parameters(_ text: String) throws -> IETF.RFC.`9421`.Parameters {
        guard case .innerList(let list) = try IETF.RFC.`9651`.List(text).members.first else { throw IETF.RFC.`9421`.Error.invalid }
        return try .init(list)
    }

    @Test
    func `the example of section 2 3 is read and written in its own order`() throws {
        let text =
            #"("@target-uri" "@authority" "date" "cache-control");keyid="test-key-rsa-pss";alg="rsa-pss-sha512""#
            + ";created=1618884475;expires=1618884775"
        let parameters = try Self.parameters(text)
        #expect(parameters.list.text == text)
        #expect(parameters.components == [.targetURI, .authority, .field(.date), .field(.cacheControl)])
        #expect(parameters.keyid == "test-key-rsa-pss")
        #expect(parameters.algorithm == .rsaPSSSHA512)
        #expect(parameters.created == .init(secondsSinceUnixEpoch: 1_618_884_475))
        #expect(parameters.expires == .init(secondsSinceUnixEpoch: 1_618_884_775))
        #expect(parameters.nonce == nil && parameters.tag == nil)
    }

    @Test
    func `is made from its parts, and an unknown parameter is kept`() throws {
        let made = try IETF.RFC.`9421`.Parameters(
            [.method],
            created: try .init(secondsSinceUnixEpoch: 5, nanosecondFraction: 9),
            expires: .init(secondsSinceUnixEpoch: 6),
            nonce: "n",
            algorithm: .ed25519,
            keyid: "k",
            tag: "t"
        )
        let text = #"("@method");created=5;expires=6;nonce="n";alg="ed25519";keyid="k";tag="t""#
        #expect(made.list.text == text)
        #expect(try made == Self.parameters(text) && made.hashValue == Self.parameters(text).hashValue)
        #expect(made.nonce == "n" && made.tag == "t")
        #expect(try Self.parameters("();foo=1").list.text == "();foo=1")
    }

    @Test
    func `a component is covered once, and the parameters do not cover themselves`() {
        #expect(throws: IETF.RFC.`9421`.Error.repeated(.field(.date).req.sf)) { try Self.parameters(#"("date";sf;req "date";req;sf)"#) }
        #expect(throws: (any Swift.Error).self) { try Self.parameters(#"("@signature-params")"#) }
    }

    @Test(arguments: ["created", "expires", "nonce", "alg", "keyid", "tag"])
    func `a parameter of a wrong type is refused`(name: String) throws {
        let error = IETF.RFC.`9421`.Error.metadata(try .init(name))
        #expect(throws: error) { try Self.parameters("();\(name)") }
        #expect(throws: error) { try Self.parameters("();\(name)=1.5") }
    }

    @Test
    func `text that a structured field cannot hold is refused`() throws {
        #expect(throws: IETF.RFC.`9421`.Error.metadata(try .init("keyid"))) {
            try IETF.RFC.`9421`.Parameters([], created: nil, keyid: "\u{E9}")
        }
        #expect(throws: IETF.RFC.`9421`.Error.metadata(try .init("created"))) {
            try IETF.RFC.`9421`.Parameters([], created: .init(secondsSinceUnixEpoch: 1_000_000_000_000_000))
        }
    }

    @Test
    func `the time and the cover that a verifier asks for are checked`() throws {
        let context = try IETF.RFC.`9421`.Context(Example.request(Example.request))
        let created = Time.Instant(secondsSinceUnixEpoch: 1000)
        let parameters = try IETF.RFC.`9421`.Parameters([.method], created: created, expires: created + .seconds(60))
        let signature = try IETF.RFC.`9421`.Signature(parameters, by: Keys.signer(nil), of: context)
        func verify(after seconds: Int, _ requirements: IETF.RFC.`9421`.Requirements = .init()) throws {
            try signature.verify(context, by: Keys.verifier(nil), at: created + .seconds(seconds), requiring: requirements)
        }
        try verify(after: 0)
        try verify(after: 59)
        #expect(throws: IETF.RFC.`9421`.Error.expired) { try verify(after: 60) }
        try verify(after: 60, .init(leeway: .seconds(1)))
        #expect(throws: IETF.RFC.`9421`.Error.premature) { try verify(after: -1) }
        try verify(after: -1, .init(leeway: .seconds(1)))
        try verify(after: 30, .init(age: .seconds(30)))
        #expect(throws: IETF.RFC.`9421`.Error.stale) { try verify(after: 31, .init(age: .seconds(30))) }
        try verify(after: 0, .init(components: [.method]))
        #expect(throws: IETF.RFC.`9421`.Error.uncovered(.authority)) { try verify(after: 0, .init(components: [.method, .authority])) }
        let undated = try IETF.RFC.`9421`.Signature(.init([.method], created: nil), by: Keys.signer(nil), of: context)
        try undated.verify(context, by: Keys.verifier(nil), at: created)
        #expect(throws: IETF.RFC.`9421`.Error.metadata(try .init("created"))) {
            try undated.verify(context, by: Keys.verifier(nil), at: created, requiring: .init(age: .seconds(1)))
        }
    }
}
