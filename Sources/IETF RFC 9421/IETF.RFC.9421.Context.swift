public import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`9421` {

    public struct Context: Sendable {

        let request: Request?

        let response: Response?

        let structures: [IETF.RFC.`9110`.Field.Name: Structure]

        public init<Content>(
            _ request: IETF.RFC.`9110`.Message.Request<Content>,
            scheme: IETF.RFC.`3986`.URI.Scheme = .https,
            structures: [IETF.RFC.`9110`.Field.Name: Structure] = [:]
        ) {
            self.request = Request(request, scheme: scheme)
            self.response = nil
            self.structures = structures
        }

        public init<Content>(
            _ response: IETF.RFC.`9110`.Message.Response<Content>,
            structures: [IETF.RFC.`9110`.Field.Name: Structure] = [:]
        ) {
            self.request = nil
            self.response = Response(response)
            self.structures = structures
        }

        public init<Content, Sent>(
            _ response: IETF.RFC.`9110`.Message.Response<Content>,
            to request: IETF.RFC.`9110`.Message.Request<Sent>,
            scheme: IETF.RFC.`3986`.URI.Scheme = .https,
            structures: [IETF.RFC.`9110`.Field.Name: Structure] = [:]
        ) {
            self.request = Request(request, scheme: scheme)
            self.response = Response(response)
            self.structures = structures
        }
    }
}
