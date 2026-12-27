import Byte
import IETF_RFC_9110
import IETF_RFC_9421
import Testing

struct Example {

    let name: String

    let label: String

    let message: String

    var base: String?

    var request: String?
}

extension Example: CustomTestStringConvertible {

    var testDescription: String { name }
}

extension Example {

    static func headers(_ text: String) throws -> IETF.RFC.`9110`.Message.Headers {
        var headers = IETF.RFC.`9110`.Message.Headers()
        for line in text.split(separator: "\n").dropFirst() {
            let colon = try #require(line.firstIndex(of: ":"))
            headers.append(try .init(name: String(line[..<colon]), value: String(line[line.index(after: colon)...])))
        }
        return headers
    }

    static func request(_ text: String) throws -> IETF.RFC.`9110`.Message.Request<[Byte]> {
        let words = try #require(text.split(separator: "\n").first).split(separator: " ")
        return .init(
            method: try #require(IETF.RFC.`9110`.Method(rawValue: String(words[0]))),
            target: try .init(words[1]),
            headers: try headers(text)
        )
    }

    static func response(_ text: String) throws -> IETF.RFC.`9110`.Message.Response<[Byte]> {
        let words = try #require(text.split(separator: "\n").first).split(separator: " ")
        return .init(status: .init(try #require(Int(words[1]))), headers: try headers(text))
    }

    func headers() throws -> IETF.RFC.`9110`.Message.Headers { try Self.headers(message) }

    func context() throws -> IETF.RFC.`9421`.Context {
        guard message.hasPrefix("HTTP/") else { return .init(try Self.request(message)) }
        guard let request else { return .init(try Self.response(message)) }
        return .init(try Self.response(message), to: try Self.request(request))
    }
}
