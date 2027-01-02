public import IETF_RFC
public import IETF_RFC_9110
public import IETF_RFC_9651

extension IETF.RFC.`9110`.Message.Headers {

    public mutating func append(
        _ signature: IETF.RFC.`9421`.Signature,
        label: IETF.RFC.`9651`.Key
    ) throws(IETF.RFC.`9421`.Error) {
        guard try IETF.RFC.`9421`.Signatures(self)[label] == nil else { throw .label(label) }
        var signatures = IETF.RFC.`9421`.Signatures()
        try signatures.insert(signature, label: label)
        guard let input = signatures.input, let value = signatures.signature else { return }
        append(.init(name: .signatureInput, value: input))
        append(.init(name: .signature, value: value))
    }

    public mutating func append(
        _ request: IETF.RFC.`9421`.Signature.Request,
        label: IETF.RFC.`9651`.Key
    ) throws(IETF.RFC.`9421`.Error) {
        guard try IETF.RFC.`9421`.Signature.Requests(self)[label] == nil else { throw .label(label) }
        var requests = IETF.RFC.`9421`.Signature.Requests()
        try requests.insert(request, label: label)
        guard let value = requests.value else { return }
        append(.init(name: .acceptSignature, value: value))
    }
}
