public import IETF_RFC_9651

extension IETF.RFC.`9421`.Signature {

    public struct Request: Sendable {

        public let components: [IETF.RFC.`9421`.Component]

        public let metadata: IETF.RFC.`9651`.Parameters

        public init(
            _ components: [IETF.RFC.`9421`.Component],
            metadata: IETF.RFC.`9651`.Parameters
        ) throws(IETF.RFC.`9421`.Error) {
            try IETF.RFC.`9421`.Parameters.check(components)
            for (key, value) in metadata {
                switch (key, value) {
                case (.created, .boolean(true)), (.expires, .boolean(true)): continue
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

extension IETF.RFC.`9421`.Signature.Request {

    public init(
        _ components: [IETF.RFC.`9421`.Component],
        timestamps: Set<Timestamp> = [],
        nonce: String? = nil,
        algorithm: IETF.RFC.`9421`.Algorithm? = nil,
        keyid: String? = nil,
        tag: String? = nil
    ) throws(IETF.RFC.`9421`.Error) {
        var metadata = IETF.RFC.`9651`.Parameters()
        if timestamps.contains(.created) { metadata[.created] = .boolean(true) }
        if timestamps.contains(.expires) { metadata[.expires] = .boolean(true) }
        metadata[.nonce] = try IETF.RFC.`9421`.Parameters.string(nonce, for: .nonce)
        metadata[.alg] = try IETF.RFC.`9421`.Parameters.string(algorithm?.description, for: .alg)
        metadata[.keyid] = try IETF.RFC.`9421`.Parameters.string(keyid, for: .keyid)
        metadata[.tag] = try IETF.RFC.`9421`.Parameters.string(tag, for: .tag)
        try self.init(components, metadata: metadata)
    }

    public init(_ list: IETF.RFC.`9651`.InnerList) throws(IETF.RFC.`9421`.Error) {
        var components: [IETF.RFC.`9421`.Component] = []
        components.reserveCapacity(list.items.count)
        for item in list.items { components.append(try .init(item)) }
        try self.init(components, metadata: list.parameters)
    }
}

extension IETF.RFC.`9421`.Signature.Request {

    public var timestamps: Set<Timestamp> {
        var timestamps: Set<Timestamp> = []
        if metadata[.created] != nil { timestamps.insert(.created) }
        if metadata[.expires] != nil { timestamps.insert(.expires) }
        return timestamps
    }

    public var nonce: String? { IETF.RFC.`9421`.Parameters.text(of: .nonce, in: metadata) }

    public var algorithm: IETF.RFC.`9421`.Algorithm? {
        IETF.RFC.`9421`.Parameters.text(of: .alg, in: metadata).map(IETF.RFC.`9421`.Algorithm.init(rawValue:))
    }

    public var keyid: String? { IETF.RFC.`9421`.Parameters.text(of: .keyid, in: metadata) }

    public var tag: String? { IETF.RFC.`9421`.Parameters.text(of: .tag, in: metadata) }

    public var list: IETF.RFC.`9651`.InnerList {
        .init(components.map(\.item), parameters: metadata)
    }
}

extension IETF.RFC.`9421`.Signature.Request: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.list == rhs.list }

    public func hash(into hasher: inout Hasher) { hasher.combine(list) }
}
