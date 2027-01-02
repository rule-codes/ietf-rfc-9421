public import IETF_RFC
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Field.Name {

    public static var signatureInput: Self { Self(unchecked: "Signature-Input") }

    public static var signature: Self { Self(unchecked: "Signature") }

    public static var acceptSignature: Self { Self(unchecked: "Accept-Signature") }
}
