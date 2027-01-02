import IETF_RFC_9110
import IETF_RFC_9421
import IETF_RFC_9651
import Testing
import Time

@Suite struct `IETF.RFC.9421.Signature.Requests Tests` {

    static let field =
        #"sig1=("@method" "@target-uri" "@authority" "content-digest" "cache-control");"#
        + #"keyid="test-key-rsa-pss";created;tag="app-123""#

    static let components: [IETF.RFC.`9421`.Component] = [
        .method, .targetURI, .authority,
        .field(.init(unchecked: "Content-Digest")), .field(.init(unchecked: "Cache-Control")),
    ]

    static func requests(_ lines: [String]) throws -> IETF.RFC.`9421`.Signature.Requests {
        try .init(lines.map { try .init($0) })
    }

    @Test
    func `the Accept-Signature of section 5 is read, and written back as it was read`() throws {
        let requests = try Self.requests([Self.field])
        #expect(requests.labels.map(\.text) == ["sig1"])
        let request = try #require(requests[.init("sig1")])
        #expect(request.components == Self.components)
        #expect(request.timestamps == [.created])
        #expect(request.keyid == "test-key-rsa-pss")
        #expect(request.tag == "app-123")
        #expect(request.nonce == nil && request.algorithm == nil)
        #expect(requests.value?.text == Self.field)
    }

    @Test
    func `a signature request of section 5 is written to a field and read back`() throws {
        let request = try IETF.RFC.`9421`.Signature.Request(
            [.status, .method.req],
            timestamps: [.created, .expires],
            nonce: "n",
            algorithm: .ed25519,
            keyid: "k",
            tag: "t"
        )
        var headers = IETF.RFC.`9110`.Message.Headers()
        try headers.append(request, label: .init("a"))
        try headers.append(.init([.method]), label: .init("b"))
        #expect(
            headers[.acceptSignature].map(\.text) == [
                #"a=("@status" "@method";req);created;expires;nonce="n";alg="ed25519";keyid="k";tag="t""#,
                #"b=("@method")"#,
            ]
        )
        let read = try IETF.RFC.`9421`.Signature.Requests(headers)
        #expect(read.labels.map(\.text) == ["a", "b"])
        #expect(try read[.init("a")] == request)
        #expect(try read[.init("a")]?.timestamps == [.created, .expires])
        #expect(try read[.init("a")]?.algorithm == .ed25519)
        #expect(throws: IETF.RFC.`9421`.Error.label(try .init("a"))) { try headers.append(request, label: .init("a")) }
    }

    @Test
    func `no request gives no field`() throws {
        #expect(IETF.RFC.`9421`.Signature.Requests().value == nil)
        #expect(try Self.requests([]) == .init())
    }

    @Test(arguments: [["a=1"], ["a=()", "a=()"], ["a=();created=1"], ["a=();expires=?0"], ["a=();nonce"]])
    func `a member that is no signature request is refused`(_ lines: [String]) {
        #expect(throws: IETF.RFC.`9421`.Error.self) { try Self.requests(lines) }
    }

    @Test
    func `a field that is no dictionary, or covers a component twice, is refused`() {
        #expect(throws: IETF.RFC.`9421`.Error.field(.acceptSignature, .end)) { try Self.requests(["a=("]) }
        #expect(throws: IETF.RFC.`9421`.Error.repeated(.method)) { try Self.requests([#"a=("@method" "@method")"#]) }
    }

    @Test
    func `the parameters that fulfil a request of section 5 hold what it asks for`() throws {
        let request = try #require(try Self.requests([Self.field])[.init("sig1")])
        let now = Time.Instant(secondsSinceUnixEpoch: 1_618_884_500)
        let parameters = try IETF.RFC.`9421`.Parameters(fulfilling: request, created: now, algorithm: .rsaPSSSHA512)
        #expect(parameters.components == Self.components)
        #expect(parameters.created == now && parameters.expires == nil)
        #expect(parameters.keyid == "test-key-rsa-pss")
        #expect(parameters.tag == "app-123")
        #expect(parameters.algorithm == .rsaPSSSHA512)
        #expect(
            try IETF.RFC.`9421`.Parameters(fulfilling: request, created: now, keyid: "test-key-rsa-pss").keyid
                == "test-key-rsa-pss"
        )
    }

    @Test
    func `parameters that leave out or contradict what a request asks for are refused`() throws {
        let request = try #require(try Self.requests([Self.field])[.init("sig1")])
        let now = Time.Instant(secondsSinceUnixEpoch: 1_618_884_500)
        #expect(throws: IETF.RFC.`9421`.Error.metadata(try .init("created"))) {
            try IETF.RFC.`9421`.Parameters(fulfilling: request)
        }
        #expect(throws: IETF.RFC.`9421`.Error.metadata(try .init("keyid"))) {
            try IETF.RFC.`9421`.Parameters(fulfilling: request, created: now, keyid: "other")
        }
    }
}
