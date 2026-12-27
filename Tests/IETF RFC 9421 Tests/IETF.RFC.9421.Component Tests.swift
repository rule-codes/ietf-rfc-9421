import Byte
import IETF_RFC_3986
import IETF_RFC_9110
import IETF_RFC_9421
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9421.Component Tests` {

    typealias Component = IETF.RFC.`9421`.Component

    typealias Context = IETF.RFC.`9421`.Context

    static func component(_ text: String) throws -> Component { try .init(.init(text)) }

    static func context(_ line: String, _ fields: [(String, String)] = [("Host", "www.example.com")]) throws -> Context {
        .init(try request(line, fields))
    }

    static func request(
        _ line: String,
        _ fields: [(String, String)]
    ) throws -> IETF.RFC.`9110`.Message.Request<[Byte]> {
        var request = try Example.request(line + " HTTP/1.1")
        for (name, value) in fields {
            request.headers.append(.init(name: try .init(name), value: .init(unchecked: value)))
        }
        return request
    }

    static let dictionary = "example-dict"

    static let fields = [
        ("Host", "www.example.com"), ("Date", "Tue, 20 Apr 2021 02:07:56 GMT"),
        ("X-OWS-Header", "  Leading and trailing whitespace.   "), ("X-Obs-Fold-Header", "Obsolete\r\n    line folding."),
        ("Cache-Control", "max-age=60"), ("Cache-Control", "   must-revalidate"),
        ("Example-Dict", " a=1,    b=2;x=1;y=2,   c=(a   b   c)"), ("X-Empty-Header", " "),
    ]

    static var values: [(Component, String)] {
        [
            (.field(.host), "www.example.com"), (.field(.date), "Tue, 20 Apr 2021 02:07:56 GMT"),
            (.field(.init(unchecked: "X-OWS-Header")), "Leading and trailing whitespace."),
            (.field(.init(unchecked: "X-Obs-Fold-Header")), "Obsolete line folding."),
            (.field(.cacheControl), "max-age=60, must-revalidate"),
            (.field(.init(unchecked: "Example-Dict")), "a=1,    b=2;x=1;y=2,   c=(a   b   c)"),
            (.field(.init(unchecked: "X-Empty-Header")), ""),
        ]
    }

    @Test(arguments: values.indices)
    func `section 2 1 gives the value of a field`(index: Int) throws {
        let (component, value) = Self.values[index]
        #expect(try Self.context("GET /", Self.fields).value(of: component) == value)
    }

    @Test
    func `section 2 1 1 writes a structured field strictly, where its type is known`() throws {
        let name = IETF.RFC.`9110`.Field.Name(unchecked: "Example-Dict")
        let request = try Self.request("GET /", Self.fields)
        let component = Component.field(name).sf
        #expect(component.description == #""example-dict";sf"#)
        #expect(try Context(request, structures: [name: .dictionary]).value(of: component) == "a=1, b=2;x=1;y=2, c=(a b c)")
        #expect(throws: IETF.RFC.`9421`.Error.component(component, .structure)) { try Context(request).value(of: component) }
        let list = Component.field(.cacheControl).sf
        #expect(
            try Context(request, structures: [.cacheControl: .item]).value(of: .field(.cacheControl)) == "max-age=60, must-revalidate"
        )
        #expect(throws: IETF.RFC.`9421`.Error.component(list, .malformed(.character(0x3D)))) {
            try Context(request, structures: [.cacheControl: .list]).value(of: list)
        }
        let item = try Self.request("GET /", [("Age", " 5;a ")])
        #expect(try Context(item, structures: [.age: .item]).value(of: .field(.age).sf) == "5;a")
        #expect(try Context(item, structures: [.age: .list]).value(of: .field(.age).sf) == "5;a")
    }

    @Test(arguments: [("a", "1"), ("d", "?1"), ("b", "2;x=1;y=2"), ("c", "(a b c)")])
    func `section 2 1 2 gives one member of a dictionary`(key: String, value: String) throws {
        let context = try Self.context("GET /", [("Example-Dict", "a=1, b=2;x=1;y=2, c=(a   b    c), d")])
        let component = Component.field(.init(unchecked: "Example-Dict")).key(try .init(key))
        #expect(component.description == "\"example-dict\";key=\"\(key)\"")
        #expect(try context.value(of: component) == value)
    }

    @Test
    func `section 2 1 3 wraps each value apart`() throws {
        let name = "Example-Header"
        let component = Component.field(.init(unchecked: name)).bs
        #expect(
            try Self.context("GET /", [(name, "value, with, lots"), (name, "of, commas")]).value(of: component)
                == ":dmFsdWUsIHdpdGgsIGxvdHM=:, :b2YsIGNvbW1hcw==:"
        )
        #expect(
            try Self.context("GET /", [(name, "value, with, lots, of, commas")]).value(of: component)
                == ":dmFsdWUsIHdpdGgsIGxvdHMsIG9mLCBjb21tYXM=:"
        )
    }

    @Test
    func `section 2 1 4 takes a trailer from the trailers alone`() throws {
        let response = IETF.RFC.`9110`.Message.Response<[Byte]>(
            status: .init(200),
            headers: [try .init(name: "Trailer", value: "Expires")],
            trailers: [try .init(name: "Expires", value: "Wed, 9 Nov 2022 07:28:00 GMT")]
        )
        let context = Context(response)
        #expect(try context.value(of: .status) == "200")
        #expect(try context.value(of: .field(.trailer)) == "Expires")
        #expect(try context.value(of: .field(.expires).tr) == "Wed, 9 Nov 2022 07:28:00 GMT")
        #expect(throws: IETF.RFC.`9421`.Error.component(.field(.expires), .absent)) { try context.value(of: .field(.expires)) }
        var request = try Self.request("GET /", [])
        request.trailers = response.trailers
        #expect(try Context(request).value(of: .field(.expires).tr) == "Wed, 9 Nov 2022 07:28:00 GMT")
        #expect(try Context(response, to: request).value(of: .field(.expires).tr.req) == "Wed, 9 Nov 2022 07:28:00 GMT")
    }

    static var derived: [(String, Component, String)] {
        [
            ("POST /path?param=value", .method, "POST"),
            ("POST /path?param=value", .targetURI, "https://www.example.com/path?param=value"),
            ("POST /path?param=value", .authority, "www.example.com"),
            ("POST /path?param=value", .scheme, "https"),
            ("POST /path?param=value", .requestTarget, "/path?param=value"),
            ("GET https://www.example.com/path?param=value", .requestTarget, "https://www.example.com/path?param=value"),
            ("CONNECT www.example.com:80", .requestTarget, "www.example.com:80"),
            ("CONNECT www.example.com:80", .authority, "www.example.com:80"),
            ("OPTIONS *", .requestTarget, "*"),
            ("OPTIONS *", .path, "/"),
            ("GET /path?param=value", .path, "/path"),
            ("GET https://WWW.Example.com:443", .path, "/"),
            ("GET https://WWW.Example.com:443", .authority, "www.example.com"),
            ("GET http://WWW.Example.com:443", .authority, "www.example.com:443"),
            ("GET HTTP://www.example.com:80/", .scheme, "http"),
            ("GET /path?param=value&foo=bar&baz=bat%2Dman", .query, "?param=value&foo=bar&baz=bat%2Dman"),
            ("POST /path?queryString", .query, "?queryString"),
            ("POST /path", .query, "?"),
            ("GET /path?param=value&foo=bar&baz=batman&qux=", .queryParameter("baz"), "batman"),
            ("GET /path?param=value&foo=bar&baz=batman&qux=", .queryParameter("qux"), ""),
            ("GET /path?param=value&foo=bar&baz=batman&qux=", .queryParameter("param"), "value"),
        ]
    }

    @Test(arguments: derived.indices)
    func `section 2 2 derives each component`(index: Int) throws {
        let (line, component, value) = Self.derived[index]
        let target = line.split(separator: " ")[1]
        guard target.hasPrefix("/") || target == "*" || target.contains("//") else {
            let authority = try IETF.RFC.`3986`.URI.Authority(target)
            let request = IETF.RFC.`9110`.Message.Request<[Byte]>(method: .connect, target: .authority(authority))
            #expect(try Context(request).value(of: component) == value)
            return
        }
        #expect(try Self.context(line).value(of: component) == value)
    }

    @Test
    func `the scheme of a request that names none is the one given`() throws {
        let request = try Self.request("GET /", [("Host", "www.example.com:80")])
        let context = Context(request, scheme: .http)
        #expect(try context.value(of: .scheme) == "http")
        #expect(try context.value(of: .authority) == "www.example.com")
        #expect(try Context(request).value(of: .authority) == "www.example.com:80")
    }

    @Test(
        arguments: [
            ("var", #""@query-param";name="var""#, "this%20is%20a%20big%0Amultiline%20value"),
            ("bar", #""@query-param";name="bar""#, "with%20plus%20whitespace"),
            ("fa\u{E7}ade\": ", #""@query-param";name="fa%C3%A7ade%22%3A%20""#, "something"),
        ]
    )
    func `section 2 2 8 encodes the name and the value of a query parameter`(name: String, identifier: String, value: String) throws {
        let context = try Self.context(
            "GET /parameters?var=this%20is%20a%20big%0Amultiline%20value&bar=with+plus+whitespace&fa%C3%A7ade%22%3A%20=something"
        )
        #expect(Component.queryParameter(name).description == identifier)
        #expect(try context.value(of: .queryParameter(name)) == value)
        #expect(try context.value(of: Self.component(identifier)) == value)
    }

    @Test(
        arguments: [
            (#""@unknown""#, .unknown), (#""@signature-params""#, .unknown), (#""@status""#, .message), (#""@method";req"#, .message),
            (#""date";foo"#, .parameter("foo")), (#""date";sf=?0"#, .parameter("sf")), (#""date";key=1"#, .parameter("key")),
            (#""date";name="a""#, .parameter("name")), (#""@method";sf"#, .parameter("sf")), (#""@method";key="a""#, .parameter("key")),
            (#""@path";name="a""#, .parameter("name")), (#""@query-param""#, .parameter("name")), (#""date";bs;sf"#, .incompatible),
            (#""date";bs;key="a""#, .incompatible), (#""age""#, .absent), (#""age";tr"#, .absent),
            (#""@query-param";name="c""#, .absent), (#""@query-param";name="a""#, .ambiguous), (#""x-dict";key="z""#, .absent),
            (#""date";key="a""#, .malformed(.character(0x54))), (#""date";sf"#, .structure), (#""x-text""#, .characters),
            (#""x-line""#, .characters),
        ] as [(String, Defect)]
    )
    func `each error of section 2 5 stops the base`(text: String, defect: Defect) throws {
        let fields = [
            ("Host", "a.example"), ("Date", "Tue"), ("X-Dict", "a=1"), ("X-Text", "caf\u{E9}"), ("X-Line", "a\n\"@method\": GET"),
        ]
        let context = try Self.context("GET /?a=1&a=2", fields)
        let component = try Self.component(text)
        #expect(throws: IETF.RFC.`9421`.Error.component(component, try defect.value)) { try context.value(of: component) }
    }

    enum Defect {
        case unknown, message, incompatible, absent, ambiguous, structure, characters
        case parameter(String)
        case malformed(IETF.RFC.`9651`.Error)

        var value: Component.Defect {
            get throws {
                switch self {
                case .unknown: .unknown
                case .message: .message
                case .incompatible: .incompatible
                case .absent: .absent
                case .ambiguous: .ambiguous
                case .structure: .structure
                case .characters: .characters
                case .parameter(let key): .parameter(try .init(key))
                case .malformed(let error): .malformed(error)
                }
            }
        }
    }

    @Test(arguments: ["GET /", "OPTIONS *"], [[], [("Host", "")], [("Host", "a"), ("Host", "b")], [("Host", "a/b")]])
    func `a request without one good Host field has no target URI`(line: String, fields: [(String, String)]) throws {
        let context = try Self.context(line, fields)
        #expect(try context.value(of: .method) == String(line.prefix { $0 != " " }))
        for component in [Component.targetURI, .authority, .path, .query] {
            #expect(throws: IETF.RFC.`9421`.Error.component(component, .absent)) { try context.value(of: component) }
        }
    }

    @Test
    func `a response holds its status, and the parts of its request only where that is known`() throws {
        let response = try Example.response(Example.response)
        let request = try Example.request(Example.request)
        #expect(throws: IETF.RFC.`9421`.Error.component(.method.req, .message)) { try Context(response).value(of: .method.req) }
        #expect(throws: IETF.RFC.`9421`.Error.component(.method, .message)) {
            try Context(response, to: request).value(of: .method)
        }
        #expect(throws: IETF.RFC.`9421`.Error.component(.status.req, .message)) {
            try Context(response, to: request).value(of: .status.req)
        }
        #expect(try Context(response, to: request).value(of: .method.req) == "POST")
        #expect(try Context(response, to: request).value(of: .field(.contentLength).req) == "18")
        #expect(try Context(response, to: request).value(of: .field(.contentLength)) == "23")
    }

    @Test
    func `the order of parameters is kept and does not tell two components apart`() throws {
        let one = try Self.component(#""foo";sf;req"#)
        let other = try Self.component(#""foo";req;sf"#)
        #expect(one == other && one.hashValue == other.hashValue)
        #expect(one.description != other.description)
        #expect(one != .field(.init(unchecked: "foo")).req)
        #expect(try Self.component(#""foo";key="a""#) != Self.component(#""foo";key="b""#))
    }

    @Test(arguments: [#""Date""#, #""""#, #""a b""#, "date", "1"])
    func `an identifier that names no component is refused`(text: String) {
        #expect(throws: IETF.RFC.`9421`.Error.identifier(text)) { try Self.component(text) }
    }

    @Test
    func `each failure says what is wrong`() throws {
        let key = try IETF.RFC.`9651`.Key("a")
        let defects: [Component.Defect] = [
            .unknown, .parameter(key), .incompatible, .message, .absent, .ambiguous, .structure, .malformed(.end), .characters,
        ]
        let errors: [IETF.RFC.`9421`.Error] =
            [
                .field(.signature, .end), .label(key), .identifier("1"), .repeated(.method), .metadata(key),
                .algorithm(named: .ed25519, key: nil), .algorithm(named: .ed25519, key: .hmacSHA256), .unsupported(.ed25519),
                .unsigned, .uncovered(.method), .expired, .premature, .stale, .invalid,
            ] + defects.map { .component(.method, $0) }
        #expect(Set(errors.map(\.description)).count == errors.count)
    }
}
