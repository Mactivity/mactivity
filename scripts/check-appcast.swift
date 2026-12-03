// Checks that website/appcast.xml still carries a valid signature for its own content, using the
// public key the app ships (project.yml, SUPublicEDKey). An installed copy refuses an update feed
// whose signature does not match, so a hand edit that is not re-signed stops updates for everyone.
// Re-sign with Sparkle's `sign_update --account mactivity website/appcast.xml`.
import CryptoKit
import Foundation

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("website/appcast.xml: \(message)\n".utf8))
    exit(1)
}

let root = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
guard let feed = try? Data(contentsOf: root.appendingPathComponent("website/appcast.xml")),
      let project = try? String(contentsOf: root.appendingPathComponent("project.yml"), encoding: .utf8)
else {
    fail("could not read the feed or project.yml")
}

/// The text between `prefix` and `suffix` on the first line that has the prefix.
func value(after prefix: String, until suffix: String, in text: String) -> String? {
    guard let start = text.range(of: prefix), let end = text.range(of: suffix, range: start.upperBound ..< text.endIndex) else {
        return nil
    }
    return String(text[start.upperBound ..< end.lowerBound])
}

guard let keyText = value(after: "SUPublicEDKey: \"", until: "\"", in: project),
      let keyData = Data(base64Encoded: keyText),
      let key = try? Curve25519.Signing.PublicKey(rawRepresentation: keyData)
else {
    fail("no SUPublicEDKey in project.yml")
}

let text = String(decoding: feed, as: UTF8.self)
guard let block = text.range(of: "<!-- sparkle-signatures:\n", options: .backwards),
      let signatureText = value(after: "edSignature: ", until: "\n", in: String(text[block.upperBound...])),
      let lengthText = value(after: "length: ", until: "\n", in: String(text[block.upperBound...])),
      let signature = Data(base64Encoded: signatureText),
      let length = Int(lengthText), length <= feed.count
else {
    fail("the signature block at the end is missing. Sign the feed; never hand-edit it.")
}

guard key.isValidSignature(signature, for: feed.prefix(length)) else {
    fail("the signature does not match the content. It was edited without re-signing; installed copies will refuse it.")
}
