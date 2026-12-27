import Byte
import IETF_RFC_9110
import IETF_RFC_9421
import IETF_RFC_9651
import Testing

@Suite struct `IETF.RFC.9421.Signatures Tests` {

    static func signatures(_ input: [String], _ signature: [String]) throws -> IETF.RFC.`9421`.Signatures {
        try .init(input: input.map { try .init($0) }, signature: signature.map { try .init($0) })
    }

    @Test(arguments: Example.all)
    func `the two fields of each example are written as they were read`(example: Example) throws {
        let headers = try example.headers()
        let signatures = try IETF.RFC.`9421`.Signatures(headers)
        #expect(signatures.input == headers[.signatureInput].first)
        #expect(signatures.signature == headers[.signature].first)
    }

    @Test
    func `labels keep their order over more than one line`() throws {
        let signatures = try Self.signatures(["b=()", "a=();created=1"], ["a=:AA==:", "b=:AQ==:"])
        #expect(signatures.labels.map(\.text) == ["b", "a"])
        #expect(signatures[try .init("b")]?.bytes.map(\.bitPattern) == [0x01])
        #expect(signatures.input?.text == "b=(), a=();created=1")
        #expect(signatures.signature?.text == "b=:AQ==:, a=:AA==:")
        #expect(try Self.signatures([], []) == .init() && IETF.RFC.`9421`.Signatures().input == nil)
    }

    @Test(
        arguments: [
            (["a=()"], []), ([], ["a=:AA==:"]), (["b=(), a=()"], ["b=:AA==:"]), (["a=()", "a=()"], ["a=:AA==:"]),
            (["a=()"], ["a=:AA==:", "a=:AQ==:"]), (["a=1"], ["a=:AA==:"]), (["a=()"], ["a=1"]), (["a=()"], ["a=(:AA==:)"]),
        ] as [([String], [String])]
    )
    func `a label that is twice in a field, in one field alone or of a wrong type is refused`(
        input: [String],
        signature: [String]
    ) throws {
        #expect(throws: IETF.RFC.`9421`.Error.label(try .init("a"))) { try Self.signatures(input, signature) }
    }

    @Test
    func `a field that is no dictionary is refused`() {
        #expect(throws: IETF.RFC.`9421`.Error.field(.signatureInput, .end)) { try Self.signatures(["a=("], []) }
        #expect(throws: IETF.RFC.`9421`.Error.field(.signature, .end)) { try Self.signatures([], ["a=:"]) }
        #expect(throws: IETF.RFC.`9421`.Error.identifier("1")) { try Self.signatures(["a=(1)"], ["a=:AA==:"]) }
    }
}
