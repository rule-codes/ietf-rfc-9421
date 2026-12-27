public import IETF_RFC
public import IETF_RFC_3986
public import IETF_RFC_9110
public import IETF_RFC_9651

extension IETF.RFC.`9110`.Message.Request {

    public mutating func sign(
        _ parameters: IETF.RFC.`9421`.Parameters,
        label: IETF.RFC.`9651`.Key,
        by signer: IETF.RFC.`9421`.Signer,
        scheme: IETF.RFC.`3986`.URI.Scheme = .https
    ) throws(IETF.RFC.`9421`.Error) {
        let context = IETF.RFC.`9421`.Context(self, scheme: scheme)
        try headers.append(.init(parameters, by: signer, of: context), label: label)
    }
}
