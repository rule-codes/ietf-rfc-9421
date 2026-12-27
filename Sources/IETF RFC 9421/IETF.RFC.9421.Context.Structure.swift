extension IETF.RFC.`9421`.Context {

    @frozen public enum Structure: Hashable {
        case item
        case list
        case dictionary
    }
}
