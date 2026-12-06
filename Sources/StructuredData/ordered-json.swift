import Foundation

/// JSON whose objects keep declaration order, so what is rendered from it is
/// byte-for-byte stable across builds (content addressing, caches, diffs).
/// `<` is escaped, so a rendered value can sit in an inline
/// `<script type="application/ld+json">` without ending it.
public indirect enum OrderedJSON:
    Sendable,
    Equatable
{
    case string(String)
    case number(Int)
    case decimal(Decimal)
    case bool(Bool)
    case array([OrderedJSON])
    case object([(String, OrderedJSON)])
    case null

    public static func == (
        lhs: OrderedJSON,
        rhs: OrderedJSON
    ) -> Bool {
        lhs.rendered() == rhs.rendered()
    }

    /// An object from members, dropping those whose value is nil.
    public static func members(
        _ members: [(String, OrderedJSON?)]
    ) -> OrderedJSON {
        .object(members.compactMap { key, value in value.map { (key, $0) } })
    }

    /// An array of strings, or nil when there are none.
    public static func strings(
        _ values: [String]?
    ) -> OrderedJSON? {
        guard let values, !values.isEmpty else { return nil }
        return .array(values.map { .string($0) })
    }

    /// The keys of an object (empty for anything else).
    public var keys: [String] {
        if case .object(let members) = self { return members.map(\.0) }
        return []
    }

    /// A member of an object.
    public subscript(
        key: String
    ) -> OrderedJSON? {
        if case .object(let members) = self { return members.first { $0.0 == key }?.1 }
        return nil
    }

    /// Pretty with two-space indents, or compact.
    public func rendered(
        pretty: Bool = true
    ) -> String {
        var out = ""
        write(into: &out, indent: pretty ? 0 : nil)
        return out
    }

    private func write(
        into out: inout String,
        indent: Int?
    ) {
        func newline(_ level: Int) {
            guard indent != nil else { return }
            out += "\n" + String(repeating: "  ", count: level)
        }
        let level = indent ?? 0
        let separator = indent == nil ? ":" : ": "

        switch self {
        case .string(let value):
            out += Self.quoted(value)
        case .number(let value):
            out += String(value)
        case .decimal(let value):
            out += NSDecimalNumber(decimal: value).stringValue
        case .bool(let value):
            out += value ? "true" : "false"
        case .null:
            out += "null"
        case .array(let items):
            guard !items.isEmpty else {
                out += "[]"
                return
            }
            out += "["
            for (index, item) in items.enumerated() {
                if index > 0 { out += "," }
                newline(level + 1)
                item.write(into: &out, indent: indent.map { _ in level + 1 })
            }
            newline(level)
            out += "]"
        case .object(let members):
            guard !members.isEmpty else {
                out += "{}"
                return
            }
            out += "{"
            for (index, member) in members.enumerated() {
                if index > 0 { out += "," }
                newline(level + 1)
                out += Self.quoted(member.0) + separator
                member.1.write(into: &out, indent: indent.map { _ in level + 1 })
            }
            newline(level)
            out += "}"
        }
    }

    public static func quoted(
        _ text: String
    ) -> String {
        var out = "\""
        for scalar in text.unicodeScalars {
            switch scalar {
            case "\"": out += "\\\""
            case "\\": out += "\\\\"
            case "\n": out += "\\n"
            case "\r": out += "\\r"
            case "\t": out += "\\t"
            // `</script>` can't end an inline JSON-LD block
            case "<": out += "\\u003c"
            default:
                if scalar.value < 0x20 {
                    out += String(format: "\\u%04x", scalar.value)
                } else {
                    out.unicodeScalars.append(scalar)
                }
            }
        }
        return out + "\""
    }
}
