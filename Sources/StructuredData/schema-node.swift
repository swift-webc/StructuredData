import Foundation

/// A schema.org entity: its type, an optional `@id`, and its properties in a
/// fixed order. Entities refer to each other by `@id` (`Reference`) rather
/// than repeating each other, so one graph per page names the organization
/// once.
public protocol SchemaNode:
    Sendable
{
    /// The schema.org types, most specific first (`["LocalBusiness",
    /// "ProfessionalService"]`).
    var types: [String] { get }
    var id: String? { get }
    /// Properties after `@type` and `@id`; nil values are left out.
    var properties: [(String, OrderedJSON?)] { get }
}

public extension SchemaNode {
    var id: String? {
        nil
    }

    /// The entity as JSON-LD (without `@context`).
    var json: OrderedJSON {
        let type: OrderedJSON = types.count == 1 ? .string(types[0]) : .array(types.map { .string($0) })
        return .members([("@type", type), ("@id", id.map { .string($0) })] + properties)
    }
}

/// A pointer to an entity elsewhere in the graph (or on another page):
/// `{"@id": "https://example.org/#organization"}`.
public struct Reference:
    Sendable,
    Hashable
{
    public let id: String

    public init(
        _ id: String
    ) {
        self.id = id
    }

    public var json: OrderedJSON {
        .object([("@id", .string(id))])
    }
}

/// Entities rendered as one JSON-LD document: `@context` and `@graph`.
public struct Graph:
    Sendable
{
    public var nodes: [any SchemaNode]

    public init(
        _ nodes: [any SchemaNode]
    ) {
        self.nodes = nodes
    }

    public var json: OrderedJSON {
        .object([
            ("@context", .string("https://schema.org")),
            ("@graph", .array(nodes.map(\.json))),
        ])
    }

    /// Compact by default, as it sits in a page's head.
    public func rendered(
        pretty: Bool = false
    ) -> String {
        json.rendered(pretty: pretty)
    }
}

/// `https://example.org` + `/path`; absolute URLs stay as they are.
public func absolute(
    _ pathOrURL: String,
    base: String
) -> String {
    let root = base.hasSuffix("/") ? String(base.dropLast()) : base
    return pathOrURL.hasPrefix("/") ? root + pathOrURL : pathOrURL
}
