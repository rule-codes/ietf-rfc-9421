public import IETF_RFC_9110
public import IETF_RFC_9651

extension IETF.RFC.`9421` {

    @frozen public enum Error: Swift.Error, Hashable {
        case field(IETF.RFC.`9110`.Field.Name, IETF.RFC.`9651`.Error)
        case label(IETF.RFC.`9651`.Key)
        case identifier(String)
        case component(Component, Component.Defect)
        case repeated(Component)
        case metadata(IETF.RFC.`9651`.Key)
        case algorithm(named: Algorithm, key: Algorithm?)
        case unsupported(Algorithm)
        case unsigned
        case uncovered(Component)
        case expired
        case premature
        case stale
        case invalid
    }
}

extension IETF.RFC.`9421`.Error: CustomStringConvertible {

    public var description: String {
        switch self {
        case .field(let name, let error): "The field '\(name)' is no dictionary of structured fields: \(error)"
        case .label(let label): "The label '\(label.text)' is used twice, has a value of a wrong type, or is in one of the two fields alone"
        case .identifier(let text): "'\(text)' identifies no component of a message"
        case .component(let component, let defect): "The component \(component) has no value: \(defect)"
        case .repeated(let component): "The component \(component) is covered twice"
        case .metadata(let key): "The signature parameter '\(key.text)' is missing or has a wrong value"

        case .algorithm(let named, let key):
            "The signature names the algorithm '\(named)', and the key is for \(key.map { "'\($0)'" } ?? "an algorithm without a name")"

        case .unsupported(let algorithm): "This key does not sign or verify with '\(algorithm)'"
        case .unsigned: "The key gives no signature"
        case .uncovered(let component): "The signature does not cover \(component)"
        case .expired: "The signature has expired"
        case .premature: "The signature was created in the future"
        case .stale: "The signature is older than is accepted"
        case .invalid: "The signature does not verify"
        }
    }
}
