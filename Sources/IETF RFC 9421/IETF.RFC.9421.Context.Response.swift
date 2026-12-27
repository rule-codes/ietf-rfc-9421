import IETF_RFC_9110

extension IETF.RFC.`9421`.Context {

    struct Response {

        let status: IETF.RFC.`9110`.Status

        let headers: IETF.RFC.`9110`.Message.Headers

        let trailers: IETF.RFC.`9110`.Message.Trailers

        init<Content>(_ message: IETF.RFC.`9110`.Message.Response<Content>) {
            status = message.status
            headers = message.headers
            trailers = message.trailers
        }
    }
}
