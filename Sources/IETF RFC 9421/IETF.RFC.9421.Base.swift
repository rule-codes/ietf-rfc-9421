public import Byte
import IETF_RFC_9651

extension IETF.RFC.`9421` {

    public struct Base: Hashable, Sendable {

        public let text: String

        public let parameters: Parameters

        public init(_ parameters: Parameters, in context: Context) throws(Error) {
            var text = ""
            for component in parameters.components {
                text += "\(component.item.text): \(try context.value(of: component))\n"
            }
            text += "\"\(Parameters.name)\": \(parameters.list.text)"
            self.text = text
            self.parameters = parameters
        }
    }
}

extension IETF.RFC.`9421`.Base {

    public var bytes: [Byte] { [Byte](utf8: text) }
}
