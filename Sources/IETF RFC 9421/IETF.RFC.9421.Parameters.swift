public import IETF_RFC_9651
public import Time

extension IETF.RFC.`9421` {

    public struct Parameters: Sendable {

        public let components: [Component]

        public let metadata: IETF.RFC.`9651`.Parameters

        public init(
            _ components: [Component],
            metadata: IETF.RFC.`9651`.Parameters
        ) throws(Error) {
            try Self.check(components)
            for (key, value) in metadata {
                switch (key, value) {
                case (.created, .integer), (.expires, .integer): continue
                case (.nonce, .string), (.alg, .string), (.keyid, .string), (.tag, .string): continue
                case (.created, _), (.expires, _), (.nonce, _), (.alg, _), (.keyid, _), (.tag, _): throw .metadata(key)
                default: continue
                }
            }
            self.components = components
            self.metadata = metadata
        }
    }
}

extension IETF.RFC.`9421`.Parameters {

    static let name = "@signature-params"

    static func check(_ components: [IETF.RFC.`9421`.Component]) throws(IETF.RFC.`9421`.Error) {
        var covered: Set<IETF.RFC.`9421`.Component> = []
        for component in components {
            guard component.name != name else { throw .component(component, .unknown) }
            guard covered.insert(component).inserted else { throw .repeated(component) }
        }
    }

    public init(
        _ components: [IETF.RFC.`9421`.Component],
        created: Time.Instant?,
        expires: Time.Instant? = nil,
        nonce: String? = nil,
        algorithm: IETF.RFC.`9421`.Algorithm? = nil,
        keyid: String? = nil,
        tag: String? = nil
    ) throws(IETF.RFC.`9421`.Error) {
        var metadata = IETF.RFC.`9651`.Parameters()
        metadata[.created] = try Self.integer(created, for: .created)
        metadata[.expires] = try Self.integer(expires, for: .expires)
        metadata[.nonce] = try Self.string(nonce, for: .nonce)
        metadata[.alg] = try Self.string(algorithm?.description, for: .alg)
        metadata[.keyid] = try Self.string(keyid, for: .keyid)
        metadata[.tag] = try Self.string(tag, for: .tag)
        try self.init(components, metadata: metadata)
    }

    public init(_ list: IETF.RFC.`9651`.InnerList) throws(IETF.RFC.`9421`.Error) {
        var components: [IETF.RFC.`9421`.Component] = []
        components.reserveCapacity(list.items.count)
        for item in list.items { components.append(try .init(item)) }
        try self.init(components, metadata: list.parameters)
    }

    static func integer(
        _ instant: Time.Instant?,
        for key: IETF.RFC.`9651`.Key
    ) throws(IETF.RFC.`9421`.Error) -> IETF.RFC.`9651`.BareItem? {
        guard let instant else { return nil }
        do throws(IETF.RFC.`9651`.Error) {
            return .integer(try .init(instant.seconds))
        } catch {
            throw .metadata(key)
        }
    }

    static func string(
        _ text: String?,
        for key: IETF.RFC.`9651`.Key
    ) throws(IETF.RFC.`9421`.Error) -> IETF.RFC.`9651`.BareItem? {
        guard let text else { return nil }
        do throws(IETF.RFC.`9651`.Error) {
            return .string(try .init(text))
        } catch {
            throw .metadata(key)
        }
    }
}

extension IETF.RFC.`9421`.Parameters {

    public var created: Time.Instant? { instant(.created) }

    public var expires: Time.Instant? { instant(.expires) }

    public var nonce: String? { Self.text(of: .nonce, in: metadata) }

    public var algorithm: IETF.RFC.`9421`.Algorithm? {
        Self.text(of: .alg, in: metadata).map(IETF.RFC.`9421`.Algorithm.init(rawValue:))
    }

    public var keyid: String? { Self.text(of: .keyid, in: metadata) }

    public var tag: String? { Self.text(of: .tag, in: metadata) }

    private func instant(_ key: IETF.RFC.`9651`.Key) -> Time.Instant? {
        guard case .integer(let seconds) = metadata[key] else { return nil }
        return Time.Instant(secondsSinceUnixEpoch: seconds.value)
    }

    static func text(of key: IETF.RFC.`9651`.Key, in metadata: IETF.RFC.`9651`.Parameters) -> String? {
        guard case .string(let string) = metadata[key] else { return nil }
        return string.text
    }
}

extension IETF.RFC.`9421`.Parameters {

    public init(
        fulfilling request: IETF.RFC.`9421`.Signature.Request,
        created: Time.Instant? = nil,
        expires: Time.Instant? = nil,
        algorithm: IETF.RFC.`9421`.Algorithm? = nil,
        keyid: String? = nil
    ) throws(IETF.RFC.`9421`.Error) {
        var metadata = request.metadata
        for (key, instant) in [(IETF.RFC.`9651`.Key.created, created), (.expires, expires)] {
            guard instant != nil || metadata[key] == nil else { throw .metadata(key) }
            metadata[key] = try Self.integer(instant, for: key)
        }
        for (key, text) in [(IETF.RFC.`9651`.Key.alg, algorithm?.description), (.keyid, keyid)] {
            guard let item = try Self.string(text, for: key) else { continue }
            if let asked = metadata[key], asked != item { throw .metadata(key) }
            metadata[key] = item
        }
        try self.init(request.components, metadata: metadata)
    }
}

extension IETF.RFC.`9421`.Parameters {

    public var list: IETF.RFC.`9651`.InnerList {
        .init(components.map(\.item), parameters: metadata)
    }
}

extension IETF.RFC.`9421`.Parameters: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.list == rhs.list }

    public func hash(into hasher: inout Hasher) { hasher.combine(list) }
}
