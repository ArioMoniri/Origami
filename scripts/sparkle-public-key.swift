// Prints the EdDSA public key that belongs to a Sparkle private key.
//
//   printf '%s' "$SPARKLE_ED_PRIVATE_KEY" | xcrun swift scripts/sparkle-public-key.swift
//
// The private key is read from standard input (the text exported by Sparkle's
// `generate_keys -x`: a base64 32-byte Ed25519 seed) and is never printed. The
// release workflow compares the output with the SPARKLE_ED_PUBLIC_KEY
// variable, so a release can never ship with a public key that does not match
// the key its updates are signed with.
//
// Exit status: 0 on success, 3 if the input is not a 32-byte base64 seed
// (for example a key in Sparkle's older format), 1 on any other error.

import CryptoKit
import Foundation

let input = String(decoding: FileHandle.standardInput.readDataToEndOfFile(), as: UTF8.self)
    .trimmingCharacters(in: .whitespacesAndNewlines)

guard let seed = Data(base64Encoded: input), seed.count == 32 else {
    FileHandle.standardError.write(Data("the private key is not a base64 32-byte Ed25519 seed\n".utf8))
    exit(3)
}

do {
    let key = try Curve25519.Signing.PrivateKey(rawRepresentation: seed)
    print(key.publicKey.rawRepresentation.base64EncodedString())
} catch {
    FileHandle.standardError.write(Data("could not load the private key\n".utf8))
    exit(1)
}
