import Byte
import IETF_RFC_3986
import IETF_RFC_9110
import WHATWG_URL_Form_Encoding

extension IETF.RFC.`9421`.Context {

    struct Request {

        let method: IETF.RFC.`9110`.Method

        let target: IETF.RFC.`9110`.Target

        let uri: IETF.RFC.`3986`.URI?

        let headers: IETF.RFC.`9110`.Message.Headers

        let trailers: IETF.RFC.`9110`.Message.Trailers

        init<Content>(
            _ message: IETF.RFC.`9110`.Message.Request<Content>,
            scheme: IETF.RFC.`3986`.URI.Scheme
        ) {
            method = message.method
            target = message.target
            uri = Self.uri(message.target, host: message.headers[.host], scheme: scheme)
            headers = message.headers
            trailers = message.trailers
        }
    }
}

extension IETF.RFC.`9421`.Context.Request {

    private static func uri(
        _ target: IETF.RFC.`9110`.Target,
        host: [IETF.RFC.`9110`.Field.Value],
        scheme: IETF.RFC.`3986`.URI.Scheme
    ) -> IETF.RFC.`3986`.URI? {
        let authority: String
        switch target {
        case .resource(let uri): return uri
        case .authority(let named): authority = text(named)

        case .origin, .asterisk:
            guard host.count == 1, let named = host.first?.text else { return nil }
            do throws(IETF.RFC.`9110`.Host.Error) {
                _ = try IETF.RFC.`9110`.Host(named)
            } catch {
                return nil
            }
            authority = named
        }
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI("\(scheme.value)://\(authority)\(target.reference ?? "")")
        } catch {
            return nil
        }
    }

    private static func text(_ authority: IETF.RFC.`3986`.URI.Authority) -> String {
        var bytes: [Byte] = []
        IETF.RFC.`3986`.URI.Authority.serialize(authority, into: &bytes)
        return String(decoding: bytes, as: UTF8.self)
    }
}

extension IETF.RFC.`9421`.Context.Request {

    func value(
        of name: IETF.RFC.`9421`.Component.Derived,
        parameter: String?
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        switch name {
        case .method: return method.description
        case .requestTarget: return requestTarget
        case .status: throw .message
        case .targetURI, .authority, .scheme, .path, .query, .queryParameter: break
        }
        guard let uri, let scheme = uri.scheme else { throw .absent }
        switch name {
        case .targetURI: return uri.value
        case .scheme: return scheme.value.lowercased()
        case .authority: return try authority(of: uri, scheme: scheme)
        case .path: return uri.path.isEmpty ? "/" : uri.path.description
        case .query: return "?" + (uri.query?.description ?? "")
        case .queryParameter: return try query(uri.query?.description ?? "", parameter: parameter)
        case .method, .requestTarget, .status: throw .unknown
        }
    }

    private var requestTarget: String {
        switch target {
        case .origin, .resource: target.reference ?? ""
        case .authority(let authority): Self.text(authority)
        case .asterisk: "*"
        }
    }

    private func authority(
        of uri: IETF.RFC.`3986`.URI,
        scheme: IETF.RFC.`3986`.URI.Scheme
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        guard let host = uri.writtenHost?.text.lowercased(), !host.isEmpty else { throw .absent }
        if let port = uri.unheldPort { return "\(host):\(port)" }
        guard let port = uri.port, port != scheme.defaultPort else { return host }
        return "\(host):\(port)"
    }

    private func query(
        _ query: String,
        parameter: String?
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        guard let parameter else { throw .parameter(.name) }
        var found: String?
        for (name, value) in WHATWG.Form_URL_Encoded.parse(query)
        where WHATWG.Form_URL_Encoded.PercentEncoding.encode(name, space: .percentEscaped) == parameter {
            guard found == nil else { throw .ambiguous }
            found = WHATWG.Form_URL_Encoded.PercentEncoding.encode(value, space: .percentEscaped)
        }
        guard let found else { throw .absent }
        return found
    }
}
