import Foundation

/// JSON-Werte behalten Propertynamen und Strings skalar-/bytegenau. Swift.Strings
/// kanonische Unicode-Gleichheit darf weder Keys zusammenlegen noch Bindungen ändern.
public indirect enum Phase0JSON: Sendable, Equatable {
    case null, bool(Bool), number(Double), string(String), array([Phase0JSON]), object([Member])
    public struct Member: Sendable, Equatable {
        public let key: String
        public var value: Phase0JSON
        public init(_ key: String, _ value: Phase0JSON) { self.key = key; self.value = value }
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.key.utf8.elementsEqual(rhs.key.utf8) && lhs.value == rhs.value
        }
    }
    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.null, .null): true
        case let (.bool(a), .bool(b)): a == b
        case let (.number(a), .number(b)): a == b
        case let (.string(a), .string(b)): a.utf8.elementsEqual(b.utf8)
        case let (.array(a), .array(b)): a == b
        case let (.object(a), .object(b)):
            a.count == b.count && a.allSatisfy { member in
                b.contains { $0.key.utf8.elementsEqual(member.key.utf8) && $0.value == member.value }
            }
        default: false
        }
    }
    public subscript(_ key: String) -> Phase0JSON {
        get { members.first { $0.key.utf8.elementsEqual(key.utf8) }?.value ?? .null }
        set {
            var values = members
            if let i = values.firstIndex(where: { $0.key.utf8.elementsEqual(key.utf8) }) { values[i].value = newValue }
            else { values.append(Member(key, newValue)) }
            self = .object(values)
        }
    }
    public var members: [Member] { if case .object(let v) = self { v } else { [] } }
    public var elements: [Phase0JSON] { if case .array(let v) = self { v } else { [] } }
    public var text: String { if case .string(let v) = self { v } else { "" } }
    public var double: Double? { if case .number(let v) = self { v } else { nil } }
    public var integer: Int? {
        guard let v = double, v.isFinite, v.rounded(.towardZero) == v,
              v >= -9_007_199_254_740_991, v <= 9_007_199_254_740_991 else { return nil }
        return Int(v)
    }
    public var boolean: Bool? { if case .bool(let v) = self { v } else { nil } }
    public var isObject: Bool { if case .object = self { true } else { false } }
    public var isArray: Bool { if case .array = self { true } else { false } }
    public var isString: Bool { if case .string = self { true } else { false } }
    public func has(_ key: String) -> Bool { members.contains { $0.key.utf8.elementsEqual(key.utf8) } }
    public static func obj(_ pairs: [String: Phase0JSON]) -> Self { .object(pairs.map { Member($0.key, $0.value) }) }
    public static func strings(_ values: [String]) -> Self { .array(values.map(Self.string)) }
}

public struct Phase0Failure: Error, Sendable, Equatable {
    public let stage: Int
    public let code: String
    public let document: String
    public let pointer: String
    public init(_ stage: Int, _ code: String, _ document: String = "data", _ pointer: String = "") {
        self.stage = stage; self.code = code; self.document = document; self.pointer = pointer
    }
    public var value: Phase0JSON { .obj([
        "stage": .number(Double(stage)), "code": .string(code),
        "document": .string(document), "pointer": .string(pointer)
    ]) }
    public func envelope(gate: Bool = false) -> Phase0JSON {
        if gate { return .obj(["releaseAuthorized": .bool(false), "error": value]) }
        return .obj(["namespace": .string(Phase0Contract.namespace),
                     "schemaVersion": .string(Phase0Contract.version), "error": value])
    }
}

public enum Phase0Pointer {
    public static func token(_ string: String) -> String {
        string.replacingOccurrences(of: "~", with: "~0").replacingOccurrences(of: "/", with: "~1")
    }
    public static func resolve(_ pointer: String, in value: Phase0JSON) throws -> Phase0JSON {
        if pointer.isEmpty { return value }
        guard pointer.first == "/" else { throw Phase0Failure(1, "pointer_syntax") }
        var current = value
        for raw in pointer.dropFirst().split(separator: "/", omittingEmptySubsequences: false) {
            let chars = Array(raw); var i = 0; var key = ""
            while i < chars.count {
                if chars[i] == "~" {
                    guard i + 1 < chars.count, chars[i + 1] == "0" || chars[i + 1] == "1" else {
                        throw Phase0Failure(1, "pointer_syntax")
                    }
                    key.append(chars[i + 1] == "0" ? "~" : "/"); i += 2
                } else { key.append(chars[i]); i += 1 }
            }
            if current.isObject {
                guard current.has(key) else { throw Phase0Failure(1, "pointer_unresolvable") }
                current = current[key]
            } else if current.isArray {
                guard key == "0" || (key.first.map { $0 >= "1" && $0 <= "9" } == true && key.allSatisfy { $0.isASCII && $0.isNumber }),
                      let index = Int(key), current.elements.indices.contains(index) else {
                    throw Phase0Failure(1, "pointer_unresolvable")
                }
                current = current.elements[index]
            } else { throw Phase0Failure(1, "pointer_unresolvable") }
        }
        return current
    }
}

public enum Phase0JCS {
    public static func parse(_ data: Data, document: String = "data") throws -> Phase0JSON {
        guard String(data: data, encoding: .utf8) != nil else { throw Phase0Failure(1, "jcs_utf8", document) }
        var parser = Parser(bytes: Array(data), document: document)
        let value = try parser.value()
        parser.whitespace()
        guard parser.index == parser.bytes.count else { throw Phase0Failure(1, "jcs_syntax", document) }
        // Vollständige Grammatik zuerst; semantische JSON-Fehler erst danach.
        if parser.duplicate { throw Phase0Failure(1, "jcs_duplicate_key", document) }
        if parser.unicode { throw Phase0Failure(1, "jcs_unicode", document) }
        if parser.range { throw Phase0Failure(1, "jcs_number_range", document) }
        return value
    }
    public static func canonical(_ value: Phase0JSON, document: String = "data") throws -> Data {
        Data(try encode(value, document).utf8)
    }
    public static func hash(_ value: Phase0JSON, document: String = "data") throws -> String {
        Phase0SHA256.hex(try canonical(value, document: document))
    }
    private static func encode(_ value: Phase0JSON, _ document: String) throws -> String {
        switch value {
        case .null: return "null"
        case .bool(let v): return v ? "true" : "false"
        case .string(let v): return quote(v)
        case .number(let v): return try number(v, document)
        case .array(let v): return "[" + (try v.map { try encode($0, document) }).joined(separator: ",") + "]"
        case .object(let members):
            let sorted = members.sorted { $0.key.utf16.lexicographicallyPrecedes($1.key.utf16) }
            var seen: Set<Data> = []
            for m in sorted {
                guard seen.insert(Data(m.key.utf8)).inserted else { throw Phase0Failure(1, "jcs_duplicate_key", document) }
            }
            return "{" + (try sorted.map { quote($0.key) + ":" + (try encode($0.value, document)) }).joined(separator: ",") + "}"
        }
    }
    private static func quote(_ string: String) -> String {
        var output = "\""
        for scalar in string.unicodeScalars {
            switch scalar.value {
            case 8: output += "\\b"
            case 9: output += "\\t"
            case 10: output += "\\n"
            case 12: output += "\\f"
            case 13: output += "\\r"
            case 34: output += "\\\""
            case 92: output += "\\\\"
            case 0...31: output += String(format: "\\u%04x", scalar.value)
            default: output.unicodeScalars.append(scalar)
            }
        }
        return output + "\""
    }
    /// Swift liefert die kürzeste round-trip Binary64-Mantisse. Die Position des
    /// Dezimalpunkts und die Exponentengrenzen folgen ausdrücklich ECMAScript.
    private static func number(_ value: Double, _ document: String) throws -> String {
        guard value.isFinite else { throw Phase0Failure(1, "jcs_nonfinite", document) }
        if value == 0 { return "0" }
        let negative = value < 0
        let raw = String(abs(value)).lowercased().split(separator: "e")
        let mantissa = String(raw[0]); let exponent = raw.count == 2 ? Int(raw[1])! : 0
        let parts = mantissa.split(separator: ".", omittingEmptySubsequences: false)
        var digits = Array(parts.joined()); var decimal = parts[0].count + exponent
        while digits.first == "0" { digits.removeFirst(); decimal -= 1 }
        while digits.last == "0" { digits.removeLast() }
        let body: String
        if decimal > 0 && decimal <= 21 {
            if decimal >= digits.count { body = String(digits) + String(repeating: "0", count: decimal - digits.count) }
            else { body = String(digits.prefix(decimal)) + "." + String(digits.dropFirst(decimal)) }
        } else if decimal <= 0 && decimal > -6 {
            body = "0." + String(repeating: "0", count: -decimal) + String(digits)
        } else {
            let suffix = digits.count > 1 ? "." + String(digits.dropFirst()) : ""
            let e = decimal - 1
            body = String(digits[0]) + suffix + "e" + (e >= 0 ? "+" : "") + String(e)
        }
        return (negative ? "-" : "") + body
    }
    private struct Parser {
        let bytes: [UInt8]
        let document: String
        var index = 0
        var duplicate = false
        var unicode = false
        var range = false
        var next: UInt8? { index < bytes.count ? bytes[index] : nil }
        func syntax() -> Phase0Failure { Phase0Failure(1, "jcs_syntax", document) }
        mutating func whitespace() { while let b = next, [9, 10, 13, 32].contains(b) { index += 1 } }
        mutating func take(_ b: UInt8) -> Bool { if next == b { index += 1; return true }; return false }
        mutating func value() throws -> Phase0JSON {
            whitespace()
            switch next {
            case 110: try literal("null"); return .null
            case 116: try literal("true"); return .bool(true)
            case 102: try literal("false"); return .bool(false)
            case 34: return .string(try string().value)
            case 91:
                index += 1; whitespace(); var result: [Phase0JSON] = []
                if take(93) { return .array(result) }
                while true {
                    result.append(try value()); whitespace()
                    if take(93) { return .array(result) }
                    guard take(44) else { throw syntax() }
                }
            case 123:
                index += 1; whitespace(); var result: [Phase0JSON.Member] = []; var keys: Set<Data> = []
                if take(125) { return .object(result) }
                while true {
                    whitespace(); let decoded = try string(); let key=decoded.value; whitespace()
                    guard take(58) else { throw syntax() }
                    let v = try value(); result.append(.init(key, v))
                    if !keys.insert(decoded.identity).inserted { duplicate = true }
                    whitespace(); if take(125) { return .object(result) }
                    guard take(44) else { throw syntax() }
                }
            case 45, (48...57)?: return try number()
            default: throw syntax()
            }
        }
        mutating func literal(_ word: String) throws {
            for b in word.utf8 { guard take(b) else { throw syntax() } }
        }
        mutating func number() throws -> Phase0JSON {
            let start = index; _ = take(45)
            if !take(48) {
                guard let b = next, b >= 49 && b <= 57 else { throw syntax() }
                index += 1; while let b = next, b >= 48 && b <= 57 { index += 1 }
            }
            if take(46) {
                let before = index; while let b = next, b >= 48 && b <= 57 { index += 1 }
                guard index > before else { throw syntax() }
            }
            if take(101) || take(69) {
                if !take(43) { _ = take(45) }
                let before = index; while let b = next, b >= 48 && b <= 57 { index += 1 }
                guard index > before else { throw syntax() }
            }
            let token = String(decoding: bytes[start..<index], as: UTF8.self)
            guard let n = Double(token), n.isFinite else { range = true; return .number(0) }
            return .number(n)
        }
        mutating func hex4() throws -> UInt32 {
            var result: UInt32 = 0
            for _ in 0..<4 {
                guard let b = next else { throw syntax() }; index += 1
                let n: UInt32
                switch b { case 48...57: n = UInt32(b - 48); case 65...70: n = UInt32(b - 55); case 97...102: n = UInt32(b - 87); default: throw syntax() }
                result = result * 16 + n
            }
            return result
        }
        mutating func string() throws -> (value:String,identity:Data) {
            guard take(34) else { throw syntax() }
            var result: [UInt8] = [], identity: [UInt8] = []
            while let b = next {
                index += 1
                if b == 34 { return (String(decoding: result, as: UTF8.self),Data(identity)) }
                guard b >= 32 else { throw syntax() }
                if b != 92 { result.append(b); identity.append(b); continue }
                guard let e = next else { throw syntax() }; index += 1
                let before=result.count
                var invalidIdentity:[UInt8]?
                switch e {
                case 34, 47, 92: result.append(e)
                case 98: result.append(8)
                case 102: result.append(12)
                case 110: result.append(10)
                case 114: result.append(13)
                case 116: result.append(9)
                case 117:
                    let first = try hex4(); var scalar = first
                    if (0xd800...0xdbff).contains(first) {
                        if index + 1 < bytes.count && bytes[index] == 92 && bytes[index + 1] == 117 {
                            let afterFirst=index
                            index += 2; let second = try hex4()
                            if (0xdc00...0xdfff).contains(second) { scalar = 0x10000 + (first - 0xd800) * 1024 + second - 0xdc00 }
                            else { index=afterFirst; unicode=true; scalar=0xfffd; invalidIdentity=[255,UInt8(first >> 8),UInt8(first & 255)] }
                        } else { unicode=true; scalar=0xfffd; invalidIdentity=[255,UInt8(first >> 8),UInt8(first & 255)] }
                    } else if (0xdc00...0xdfff).contains(first) { unicode=true; scalar=0xfffd; invalidIdentity=[255,UInt8(first >> 8),UInt8(first & 255)] }
                    result.append(contentsOf: String(Unicode.Scalar(scalar)!).utf8)
                default: throw syntax()
                }
                // Ungueltige Surrogates duerfen vor der Diagnose keine Keys
                // durch Ersatzzeichen zusammenlegen. 0xff ist kein UTF-8-Byte
                // einer gueltigen Quelle und bildet eine getrennte Identitaet.
                identity.append(contentsOf:invalidIdentity ?? Array(result.dropFirst(before)))
            }
            throw syntax()
        }
    }
}

/// SHA-256 über bereits validierte JCS-Bytes; keine native JSON-Serialisierung.
public enum Phase0SHA256 {
    public static func hex(_ data: Data) -> String {
        let k: [UInt32] = [0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2]
        func r(_ x: UInt32, _ n: UInt32) -> UInt32 { (x >> n) | (x << (32 - n)) }
        var bytes = Array(data); let length = UInt64(bytes.count) * 8
        bytes.append(128); while bytes.count % 64 != 56 { bytes.append(0) }
        for shift in stride(from: 56, through: 0, by: -8) { bytes.append(UInt8((length >> shift) & 255)) }
        var h: [UInt32] = [0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19]
        for offset in stride(from: 0, to: bytes.count, by: 64) {
            var w = [UInt32](repeating: 0, count: 64)
            for i in 0..<16 { for j in 0..<4 { w[i] = (w[i] << 8) | UInt32(bytes[offset + i * 4 + j]) } }
            for i in 16..<64 {
                let a = w[i - 15], b = w[i - 2]
                w[i] = w[i - 16] &+ (r(a,7) ^ r(a,18) ^ (a >> 3)) &+ w[i - 7] &+ (r(b,17) ^ r(b,19) ^ (b >> 10))
            }
            var a=h[0], b=h[1], c=h[2], d=h[3], e=h[4], f=h[5], g=h[6], z=h[7]
            for i in 0..<64 {
                let t1 = z &+ (r(e,6) ^ r(e,11) ^ r(e,25)) &+ ((e & f) ^ (~e & g)) &+ k[i] &+ w[i]
                let t2 = (r(a,2) ^ r(a,13) ^ r(a,22)) &+ ((a & b) ^ (a & c) ^ (b & c))
                z=g; g=f; f=e; e=d &+ t1; d=c; c=b; b=a; a=t1 &+ t2
            }
            for (i,v) in [a,b,c,d,e,f,g,z].enumerated() { h[i] = h[i] &+ v }
        }
        return h.map { String(format: "%08x", $0) }.joined()
    }
}
