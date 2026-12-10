import Foundation
import EvidenceKit

// Nur CI-Transport: im temporaeren Runner-Package gegen echtes EvidenceKit bauen.
// Keine Sollwerte, keine eigene JCS-/Pointerimplementierung, kein Produktumbau.
@main
struct Phase0Standards {
    static func evaluate(_ value: Phase0JSON) throws -> Phase0JSON {
        guard value.isObject, value["mode"].isString else {
            throw Phase0Failure(2, "invalid_adapter_input")
        }
        let mode = value["mode"].text
        let keys = Set(value.members.map { $0.key })
        if mode == "pointer" {
            guard keys == Set(["mode", "document", "pointer"]), value["pointer"].isString else {
                throw Phase0Failure(2, "invalid_adapter_input")
            }
            do {
                return .obj(["value": try Phase0Pointer.resolve(value["pointer"].text, in: value["document"])])
            } catch let error as Phase0Failure {
                return .obj(["error": .string(error.code)])
            }
        }
        guard mode == "binary64" else { throw Phase0Failure(2, "invalid_adapter_mode") }
        guard keys == Set(["mode", "inputHex"]), value["inputHex"].isString else {
            throw Phase0Failure(2, "invalid_adapter_input")
        }
        let hex = value["inputHex"].text
        guard hex.utf8.count == 16,
              hex.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
              let bits = UInt64(hex, radix: 16) else {
            throw Phase0Failure(2, "invalid_adapter_input")
        }
        do {
            let bytes = try Phase0JCS.canonical(.number(Double(bitPattern: bits)))
            return .obj(["canonicalHex": .string(bytes.map { String(format: "%02x", $0) }.joined())])
        } catch let error as Phase0Failure {
            return .obj(["error": .string(error.code), "digest": .null,
                         "stage": .number(Double(error.stage)), "pointer": .string(error.pointer)])
        }
    }

    static func main() {
        do {
            let input = try Phase0JCS.parse(FileHandle.standardInput.readDataToEndOfFile())
            let result = try evaluate(input)
            FileHandle.standardOutput.write(try Phase0JCS.canonical(result) + Data([10]))
        } catch {
            let failure = (error as? Phase0Failure) ?? Phase0Failure(2, "adapter_failure")
            if let bytes = try? Phase0JCS.canonical(failure.envelope()) {
                FileHandle.standardError.write(bytes + Data([10]))
            }
            exit(2)
        }
    }
}
