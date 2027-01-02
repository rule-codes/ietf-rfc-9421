extension IETF.RFC.`9421`.Signature.Request {

    public enum Timestamp: Hashable, Sendable {
        case created
        case expires
    }
}
