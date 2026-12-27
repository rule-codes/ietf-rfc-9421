public import Byte
public import Time

extension IETF.RFC.`9421` {

    public struct Signature: Hashable, Sendable {

        public let parameters: Parameters

        public let bytes: [Byte]

        public init(_ bytes: [Byte], parameters: Parameters) {
            self.bytes = bytes
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9421`.Signature {

    public init(
        _ parameters: IETF.RFC.`9421`.Parameters,
        by signer: IETF.RFC.`9421`.Signer,
        of context: IETF.RFC.`9421`.Context
    ) throws(IETF.RFC.`9421`.Error) {
        try parameters.check(signer.algorithm)
        guard let bytes = signer.function(try IETF.RFC.`9421`.Base(parameters, in: context).bytes) else { throw .unsigned }
        self.init(bytes, parameters: parameters)
    }

    public func verify(
        _ context: IETF.RFC.`9421`.Context,
        by verifier: IETF.RFC.`9421`.Verifier,
        at now: Time.Instant,
        requiring requirements: IETF.RFC.`9421`.Requirements = .init()
    ) throws(IETF.RFC.`9421`.Error) {
        try requirements.check(parameters, at: now)
        try parameters.check(verifier.algorithm)
        guard verifier.function(bytes, try IETF.RFC.`9421`.Base(parameters, in: context).bytes) else { throw .invalid }
    }
}

extension IETF.RFC.`9421`.Parameters {

    fileprivate func check(_ key: IETF.RFC.`9421`.Algorithm?) throws(IETF.RFC.`9421`.Error) {
        guard let algorithm, algorithm != key else { return }
        throw .algorithm(named: algorithm, key: key)
    }
}
