public import IETF_RFC_9651

extension IETF.RFC.`9421`.Component {

    @frozen public enum Defect: Swift.Error, Hashable {
        case unknown
        case parameter(IETF.RFC.`9651`.Key)
        case incompatible
        case message
        case absent
        case ambiguous
        case structure
        case malformed(IETF.RFC.`9651`.Error)
        case characters
    }
}

extension IETF.RFC.`9421`.Component.Defect: CustomStringConvertible {

    public var description: String {
        switch self {
        case .unknown: "no derived component has this name"
        case .parameter(let key): "the parameter '\(key.text)' is unknown, has a wrong value or does not belong to it"
        case .incompatible: "its parameters exclude each other"
        case .message: "the message that it asks for is not there, or is of the other kind"
        case .absent: "the message does not hold it"
        case .ambiguous: "the query holds it more than once"
        case .structure: "the type of this structured field is not known, or is no dictionary"
        case .malformed(let error): "the field is no structured field of its type: \(error)"
        case .characters: "its value holds a character that a signature base may not hold"
        }
    }
}
