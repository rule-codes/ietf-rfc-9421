import Time

extension IETF.RFC.`9421` {

    public struct Requirements: Hashable, Sendable {

        public var components: [Component]

        public var age: Swift.Duration?

        public var leeway: Swift.Duration

        public init(
            components: [Component] = [],
            age: Swift.Duration? = nil,
            leeway: Swift.Duration = .zero
        ) {
            self.components = components
            self.age = age
            self.leeway = leeway
        }
    }
}

extension IETF.RFC.`9421`.Requirements {

    func check(
        _ parameters: IETF.RFC.`9421`.Parameters,
        at now: Time.Instant
    ) throws(IETF.RFC.`9421`.Error) {
        let covered = Set(parameters.components)
        for component in components where !covered.contains(component) { throw .uncovered(component) }
        if let expires = parameters.expires, now - expires >= leeway { throw .expired }
        if let created = parameters.created, created - now > leeway { throw .premature }
        guard let age else { return }
        guard let created = parameters.created else { throw .metadata(.created) }
        guard now - created <= age + leeway else { throw .stale }
    }
}
