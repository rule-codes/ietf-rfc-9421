import Byte
import IETF_RFC_9110
import IETF_RFC_9651

extension IETF.RFC.`9421`.Context {

    public func value(
        of component: IETF.RFC.`9421`.Component
    ) throws(IETF.RFC.`9421`.Error) -> String {
        do throws(IETF.RFC.`9421`.Component.Defect) {
            let selection = try IETF.RFC.`9421`.Component.Selection(component)
            guard !selection.flags.contains(.req) || (response != nil && request != nil) else { throw .message }
            let isDerived = component.name.utf8.first == UInt8(ascii: "@")
            let value =
                isDerived
                ? try derived(component.name, selection)
                : try field(.init(unchecked: component.name), selection)
            guard value.utf8.allSatisfy({ (0x20...0x7E).contains($0) || ($0 == 0x09 && !isDerived) }) else {
                throw .characters
            }
            return value
        } catch {
            throw .component(component, error)
        }
    }

    private func derived(
        _ name: String,
        _ selection: IETF.RFC.`9421`.Component.Selection
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        guard let name = IETF.RFC.`9421`.Component.Derived(rawValue: name) else { throw .unknown }
        if let flag = selection.flags.first(where: { $0 != .req }) { throw .parameter(flag) }
        guard selection.key == nil else { throw .parameter(.key) }
        guard selection.name == nil || name == .queryParameter else { throw .parameter(.name) }
        if let response, !selection.flags.contains(.req) {
            guard name == .status else { throw .message }
            return String(response.status.code)
        }
        guard let request else { throw .message }
        return try request.value(of: name, parameter: selection.name)
    }

    private func field(
        _ name: IETF.RFC.`9110`.Field.Name,
        _ selection: IETF.RFC.`9421`.Component.Selection
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        guard selection.name == nil else { throw .parameter(.name) }
        let lines = lines(name, selection).map(Self.canonical)
        guard !lines.isEmpty else { throw .absent }
        if selection.flags.contains(.bs) {
            return IETF.RFC.`9651`.List(lines.map { .item(.init(.byteSequence($0))) }).text ?? ""
        }
        var text = ""
        for index in lines.indices {
            if index > 0 { text += ", " }
            text += String(decoding: lines[index], as: UTF8.self)
        }
        if let key = selection.key { return try member(key, of: text, structures[name] ?? .dictionary) }
        return selection.flags.contains(.sf) ? try strict(text, structures[name]) : text
    }

    private func lines(
        _ name: IETF.RFC.`9110`.Field.Name,
        _ selection: IETF.RFC.`9421`.Component.Selection
    ) -> [IETF.RFC.`9110`.Field.Value] {
        let isTrailer = selection.flags.contains(.tr)
        if let response, !selection.flags.contains(.req) {
            return isTrailer ? response.trailers[name] : response.headers[name]
        }
        guard let request else { return [] }
        return isTrailer ? request.trailers[name] : request.headers[name]
    }

    private func member(
        _ key: String,
        of text: String,
        _ structure: Structure
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        guard structure == .dictionary else { throw .structure }
        let member: IETF.RFC.`9651`.Member?
        do throws(IETF.RFC.`9651`.Error) {
            member = try IETF.RFC.`9651`.Dictionary(text)[.init(unchecked: key)]
        } catch {
            throw .malformed(error)
        }
        guard let member else { throw .absent }
        return member.text
    }

    private func strict(
        _ text: String,
        _ structure: Structure?
    ) throws(IETF.RFC.`9421`.Component.Defect) -> String {
        guard let structure else { throw .structure }
        do throws(IETF.RFC.`9651`.Error) {
            switch structure {
            case .item: return try IETF.RFC.`9651`.Item(text).text
            case .list: return try IETF.RFC.`9651`.List(text).text ?? ""
            case .dictionary: return try IETF.RFC.`9651`.Dictionary(text).text ?? ""
            }
        } catch {
            throw .malformed(error)
        }
    }
}

extension IETF.RFC.`9421`.Context {

    private static func canonical(_ value: IETF.RFC.`9110`.Field.Value) -> [Byte] {
        var output: [UInt8] = []
        var rest = value.bytes.map(\.bitPattern)[...]
        while let byte = rest.popFirst() {
            guard byte == 0x0D, rest.first == 0x0A, let next = rest.dropFirst().first, isWhitespace(next) else {
                output.append(byte)
                continue
            }
            while let last = output.last, isWhitespace(last) { output.removeLast() }
            rest = rest.dropFirst().drop(while: isWhitespace)
            output.append(0x20)
        }
        while let last = output.last, isWhitespace(last) { output.removeLast() }
        return output.drop(while: isWhitespace).map(Byte.init(bitPattern:))
    }

    private static func isWhitespace(_ byte: UInt8) -> Bool {
        byte == 0x20 || byte == 0x09
    }
}
