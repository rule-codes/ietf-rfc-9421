import Byte
public import IETF_RFC_9110
public import IETF_RFC_9651

extension IETF.RFC.`9421` {

    public struct Signatures: Hashable, Sendable {

        public private(set) var labels: [IETF.RFC.`9651`.Key]

        var members: [IETF.RFC.`9651`.Key: Signature]

        public init() {
            labels = []
            members = [:]
        }
    }
}

extension IETF.RFC.`9421`.Signatures {

    public init(
        input: [IETF.RFC.`9110`.Field.Value],
        signature: [IETF.RFC.`9110`.Field.Value]
    ) throws(IETF.RFC.`9421`.Error) {
        self.init()
        let inputs = try Self.members(input, of: .signatureInput)
        let values = try Self.members(signature, of: .signature)
        for (label, _) in values where inputs[label] == nil { throw .label(label) }
        for (label, member) in inputs {
            guard case .innerList(let list) = member, case .item(let item) = values[label],
                case .byteSequence(let bytes) = item.value
            else { throw .label(label) }
            try insert(.init(bytes, parameters: .init(list)), label: label)
        }
    }

    public init(_ headers: IETF.RFC.`9110`.Message.Headers) throws(IETF.RFC.`9421`.Error) {
        try self.init(input: headers[.signatureInput], signature: headers[.signature])
    }

    private static func members(
        _ lines: [IETF.RFC.`9110`.Field.Value],
        of name: IETF.RFC.`9110`.Field.Name
    ) throws(IETF.RFC.`9421`.Error) -> IETF.RFC.`9651`.Dictionary {
        var members = IETF.RFC.`9651`.Dictionary()
        for line in lines {
            let read: IETF.RFC.`9651`.Dictionary
            do throws(IETF.RFC.`9651`.Error) {
                read = try .init(line.text, edition: .`8941`)
            } catch {
                throw .field(name, error)
            }
            for (label, member) in read {
                guard members[label] == nil else { throw .label(label) }
                members[label] = member
            }
        }
        return members
    }
}

extension IETF.RFC.`9421`.Signatures {

    public subscript(label: IETF.RFC.`9651`.Key) -> IETF.RFC.`9421`.Signature? {
        members[label]
    }

    public mutating func insert(
        _ signature: IETF.RFC.`9421`.Signature,
        label: IETF.RFC.`9651`.Key
    ) throws(IETF.RFC.`9421`.Error) {
        guard members[label] == nil else { throw .label(label) }
        members[label] = signature
        labels.append(label)
    }

    public var input: IETF.RFC.`9110`.Field.Value? {
        value { .innerList($0.parameters.list) }
    }

    public var signature: IETF.RFC.`9110`.Field.Value? {
        value { .item(.init(.byteSequence($0.bytes))) }
    }

    private func value(
        _ member: (IETF.RFC.`9421`.Signature) -> IETF.RFC.`9651`.Member
    ) -> IETF.RFC.`9110`.Field.Value? {
        var dictionary = IETF.RFC.`9651`.Dictionary()
        for label in labels { dictionary[label] = members[label].map(member) }
        return dictionary.text.map(IETF.RFC.`9110`.Field.Value.init(unchecked:))
    }
}
