import IETF_RFC_9651

extension IETF.RFC.`9421`.Component {

    struct Selection {

        var flags: Set<IETF.RFC.`9651`.Key> = []

        var key: String?

        var name: String?
    }
}

extension IETF.RFC.`9421`.Component.Selection {

    init(_ component: IETF.RFC.`9421`.Component) throws(IETF.RFC.`9421`.Component.Defect) {
        for (key, value) in component.parameters {
            switch (key, value) {
            case (.sf, .boolean(true)), (.bs, .boolean(true)), (.tr, .boolean(true)), (.req, .boolean(true)):
                flags.insert(key)

            case (.key, .string(let text)): self.key = text.text
            case (.name, .string(let text)): name = text.text
            default: throw .parameter(key)
            }
        }
        guard !flags.contains(.bs) || (!flags.contains(.sf) && key == nil) else { throw .incompatible }
    }
}
