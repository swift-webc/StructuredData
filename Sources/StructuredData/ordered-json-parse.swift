import Foundation

public extension OrderedJSON {
    struct ParseError:
        Error,
        Sendable,
        CustomStringConvertible
    {
        public let offset: Int
        public let reason: String

        public var description: String {
            "JSON at byte \(offset): \(reason)"
        }
    }

    /// JSON text as it reads, objects in their written order (a JSON-LD
    /// block from a page, to check against `RichResult`). Integers without a
    /// fraction or exponent are `.number`, other numbers `.decimal`.
    static func parse(
        _ text: String
    ) throws -> OrderedJSON {
        var parser = Parser(bytes: Array(text.utf8))
        parser.skipSpace()
        let value = try parser.value(depth: 0)
        parser.skipSpace()
        guard parser.index == parser.bytes.count else {
            throw parser.error("text after the value")
        }
        return value
    }

    /// Every object with an `@type` in this value, depth first (a graph's
    /// nodes and what they nest).
    var typedNodes: [OrderedJSON] {
        var out: [OrderedJSON] = []
        func visit(_ value: OrderedJSON) {
            switch value {
            case .object(let members):
                if self.isTyped(value) { out.append(value) }
                members.forEach { visit($0.1) }
            case .array(let items):
                items.forEach(visit)
            default:
                break
            }
        }
        visit(self)
        return out
    }

    /// `@type` as a list (one string or an array of them).
    var types: [String] {
        switch self["@type"] {
        case .string(let type)?: return [type]
        case .array(let items)?: return items.compactMap { if case .string(let type) = $0 { return type } else { return nil } }
        default: return []
        }
    }

    /// The text of a string, number or decimal.
    var scalarText: String? {
        switch self {
        case .string(let text): return text
        case .number(let value): return String(value)
        case .decimal(let value): return NSDecimalNumber(decimal: value).stringValue
        default: return nil
        }
    }

    private func isTyped(
        _ value: OrderedJSON
    ) -> Bool {
        value["@type"] != nil
    }
}

private struct Parser {
    let bytes: [UInt8]
    var index = 0

    func error(
        _ reason: String
    ) -> OrderedJSON.ParseError {
        .init(offset: index, reason: reason)
    }

    mutating func skipSpace() {
        while index < bytes.count, [0x20, 0x0A, 0x0D, 0x09].contains(bytes[index]) {
            index += 1
        }
    }

    mutating func expect(
        _ literal: String
    ) throws {
        for byte in literal.utf8 {
            guard index < bytes.count, bytes[index] == byte else { throw error("expected \(literal)") }
            index += 1
        }
    }

    mutating func value(
        depth: Int
    ) throws -> OrderedJSON {
        guard depth < 512 else { throw error("nested too deep") }
        guard index < bytes.count else { throw error("unexpected end") }
        switch bytes[index] {
        case UInt8(ascii: "{"):
            index += 1
            var members: [(String, OrderedJSON)] = []
            skipSpace()
            if index < bytes.count, bytes[index] == UInt8(ascii: "}") {
                index += 1
                return .object(members)
            }
            while true {
                skipSpace()
                let key = try string()
                skipSpace()
                try expect(":")
                skipSpace()
                members.append((key, try value(depth: depth + 1)))
                skipSpace()
                guard index < bytes.count else { throw error("unclosed object") }
                if bytes[index] == UInt8(ascii: ",") { index += 1; continue }
                if bytes[index] == UInt8(ascii: "}") { index += 1; return .object(members) }
                throw error("expected , or }")
            }
        case UInt8(ascii: "["):
            index += 1
            var items: [OrderedJSON] = []
            skipSpace()
            if index < bytes.count, bytes[index] == UInt8(ascii: "]") {
                index += 1
                return .array(items)
            }
            while true {
                skipSpace()
                items.append(try value(depth: depth + 1))
                skipSpace()
                guard index < bytes.count else { throw error("unclosed array") }
                if bytes[index] == UInt8(ascii: ",") { index += 1; continue }
                if bytes[index] == UInt8(ascii: "]") { index += 1; return .array(items) }
                throw error("expected , or ]")
            }
        case UInt8(ascii: "\""):
            return .string(try string())
        case UInt8(ascii: "t"):
            try expect("true")
            return .bool(true)
        case UInt8(ascii: "f"):
            try expect("false")
            return .bool(false)
        case UInt8(ascii: "n"):
            try expect("null")
            return .null
        default:
            return try number()
        }
    }

    mutating func string() throws -> String {
        guard index < bytes.count, bytes[index] == UInt8(ascii: "\"") else { throw error("expected a string") }
        index += 1
        var out: [UInt8] = []
        while index < bytes.count {
            let byte = bytes[index]
            index += 1
            switch byte {
            case UInt8(ascii: "\""):
                return String(decoding: out, as: UTF8.self)
            case UInt8(ascii: "\\"):
                guard index < bytes.count else { throw error("unfinished escape") }
                let escape = bytes[index]
                index += 1
                switch escape {
                case UInt8(ascii: "\""): out.append(escape)
                case UInt8(ascii: "\\"): out.append(escape)
                case UInt8(ascii: "/"): out.append(escape)
                case UInt8(ascii: "b"): out.append(0x08)
                case UInt8(ascii: "f"): out.append(0x0C)
                case UInt8(ascii: "n"): out.append(0x0A)
                case UInt8(ascii: "r"): out.append(0x0D)
                case UInt8(ascii: "t"): out.append(0x09)
                case UInt8(ascii: "u"):
                    var scalar = try hex4()
                    // a surrogate pair
                    if (0xD800...0xDBFF).contains(scalar) {
                        try expect("\\u")
                        let low = try hex4()
                        guard (0xDC00...0xDFFF).contains(low) else { throw error("invalid surrogate pair") }
                        scalar = 0x10000 + ((scalar - 0xD800) << 10) + (low - 0xDC00)
                    }
                    guard let unicode = Unicode.Scalar(scalar) else { throw error("invalid \\u escape") }
                    out.append(contentsOf: Array(String(Character(unicode)).utf8))
                default:
                    throw error("invalid escape")
                }
            default:
                guard byte >= 0x20 else { throw error("control character in a string") }
                out.append(byte)
            }
        }
        throw error("unclosed string")
    }

    mutating func hex4() throws -> UInt32 {
        guard index + 4 <= bytes.count, let value = UInt32(String(decoding: bytes[index..<index + 4], as: UTF8.self), radix: 16) else {
            throw error("invalid \\u escape")
        }
        index += 4
        return value
    }

    mutating func number() throws -> OrderedJSON {
        let start = index
        if index < bytes.count, bytes[index] == UInt8(ascii: "-") { index += 1 }
        var integral = true
        while index < bytes.count {
            let byte = bytes[index]
            if (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(byte) {
                index += 1
            } else if [UInt8(ascii: "."), UInt8(ascii: "e"), UInt8(ascii: "E"), UInt8(ascii: "+"), UInt8(ascii: "-")].contains(byte) {
                integral = false
                index += 1
            } else {
                break
            }
        }
        let text = String(decoding: bytes[start..<index], as: UTF8.self)
        guard !text.isEmpty, text != "-" else { throw error("unexpected character") }
        if integral, let value = Int(text) { return .number(value) }
        guard let value = Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) else { throw error("invalid number \(text)") }
        return .decimal(value)
    }
}
