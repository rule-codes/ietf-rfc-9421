public import IETF_RFC_9110
public import IETF_RFC_9651
import WHATWG_URL_Form_Encoding

extension IETF.RFC.`9421` {

    public struct Component: Sendable {

        public let name: String

        public private(set) var parameters: IETF.RFC.`9651`.Parameters

        init(name: String, parameters: IETF.RFC.`9651`.Parameters = [:]) {
            self.name = name
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9421`.Component {

    public init(_ item: IETF.RFC.`9651`.Item) throws(IETF.RFC.`9421`.Error) {
        guard case .string(let name) = item.value else { throw .identifier(item.text) }
        let isDerived = name.text.utf8.first == UInt8(ascii: "@")
        let isField =
            !name.text.isEmpty
            && name.text.utf8.allSatisfy {
                IETF.RFC.`9110`.Token.isTchar($0) && !(UInt8(ascii: "A")...UInt8(ascii: "Z")).contains($0)
            }
        guard isDerived || isField else { throw .identifier(item.text) }
        self.init(name: name.text, parameters: item.parameters)
    }

    public static func field(_ name: IETF.RFC.`9110`.Field.Name) -> Self {
        Self(name: name.description.lowercased())
    }

    public static func queryParameter(_ name: String) -> Self {
        let encoded = WHATWG.Form_URL_Encoded.PercentEncoding.encode(name, space: .percentEscaped)
        return Self.derived(.queryParameter).adding(.name, .string(.init(unchecked: encoded)))
    }

    static func derived(_ name: Derived) -> Self {
        Self(name: name.rawValue)
    }
}

extension IETF.RFC.`9421`.Component {

    public static var method: Self { derived(.method) }

    public static var targetURI: Self { derived(.targetURI) }

    public static var authority: Self { derived(.authority) }

    public static var scheme: Self { derived(.scheme) }

    public static var requestTarget: Self { derived(.requestTarget) }

    public static var path: Self { derived(.path) }

    public static var query: Self { derived(.query) }

    public static var status: Self { derived(.status) }
}

extension IETF.RFC.`9421`.Component {

    public var sf: Self { adding(.sf, .boolean(true)) }

    public var bs: Self { adding(.bs, .boolean(true)) }

    public var tr: Self { adding(.tr, .boolean(true)) }

    public var req: Self { adding(.req, .boolean(true)) }

    public func key(_ key: IETF.RFC.`9651`.Key) -> Self {
        adding(.key, .string(.init(unchecked: key.text)))
    }

    func adding(_ key: IETF.RFC.`9651`.Key, _ value: IETF.RFC.`9651`.BareItem) -> Self {
        var copy = self
        copy.parameters[key] = value
        return copy
    }
}

extension IETF.RFC.`9421`.Component {

    public var item: IETF.RFC.`9651`.Item {
        .init(.string(.init(unchecked: name)), parameters: parameters)
    }
}

extension IETF.RFC.`9421`.Component: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.name == rhs.name && lhs.parameters.count == rhs.parameters.count
            && lhs.parameters.allSatisfy { rhs.parameters[$0.key] == $0.value }
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(Set(parameters.map(\.key)))
    }
}

extension IETF.RFC.`9421`.Component: CustomStringConvertible {

    public var description: String { item.text }
}
