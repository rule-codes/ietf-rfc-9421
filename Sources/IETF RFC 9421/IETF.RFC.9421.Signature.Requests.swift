public import IETF_RFC_9110
public import IETF_RFC_9651

extension IETF.RFC.`9421`.Signature {

    public struct Requests: Hashable, Sendable {

        public private(set) var labels: [IETF.RFC.`9651`.Key]

        var members: [IETF.RFC.`9651`.Key: Request]

        public init() {
            labels = []
            members = [:]
        }
    }
}

extension IETF.RFC.`9421`.Signature.Requests {

    public init(_ lines: [IETF.RFC.`9110`.Field.Value]) throws(IETF.RFC.`9421`.Error) {
        self.init()
        for (label, member) in try IETF.RFC.`9421`.Signatures.members(lines, of: .acceptSignature) {
            guard case .innerList(let list) = member else { throw .label(label) }
            try insert(.init(list), label: label)
        }
    }

    public init(_ headers: IETF.RFC.`9110`.Message.Headers) throws(IETF.RFC.`9421`.Error) {
        try self.init(headers[.acceptSignature])
    }
}

extension IETF.RFC.`9421`.Signature.Requests {

    public subscript(label: IETF.RFC.`9651`.Key) -> IETF.RFC.`9421`.Signature.Request? {
        members[label]
    }

    public mutating func insert(
        _ request: IETF.RFC.`9421`.Signature.Request,
        label: IETF.RFC.`9651`.Key
    ) throws(IETF.RFC.`9421`.Error) {
        guard members[label] == nil else { throw .label(label) }
        members[label] = request
        labels.append(label)
    }

    public var value: IETF.RFC.`9110`.Field.Value? {
        var dictionary = IETF.RFC.`9651`.Dictionary()
        for label in labels { dictionary[label] = members[label].map { .innerList($0.list) } }
        return dictionary.text.map(IETF.RFC.`9110`.Field.Value.init(unchecked:))
    }
}
