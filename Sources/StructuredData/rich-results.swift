import Foundation

/// Google Search's structured-data features: which properties a type needs
/// for its rich result, which it recommends, and where Google says so.
/// Research notes: plans/code/sdks/google/products/search-structured-data.md.
/// The types in this library already require what can be required; this
/// catalog checks what a type can't enforce (recommended properties, one of
/// several, nested requirements) on the rendered JSON.
public struct RichResult:
    Sendable,
    Hashable
{
    /// The schema.org type it applies to.
    public let type: String
    public let feature: String
    /// Property paths (`reviewRating.ratingValue`) that must be present.
    public let required: [String]
    /// Groups of which at least one property must be present.
    public let oneOf: [[String]]
    public let recommended: [String]
    public let documentation: String
    /// Whether a local service business can get this rich result, and why
    /// not when it can't (the research notes have the dates and sources).
    public let eligibility: String

    public init(
        type: String,
        feature: String,
        required: [String] = [],
        oneOf: [[String]] = [],
        recommended: [String] = [],
        documentation: String,
        eligibility: String = "eligible"
    ) {
        self.type = type
        self.feature = feature
        self.required = required
        self.oneOf = oneOf
        self.recommended = recommended
        self.documentation = documentation
        self.eligibility = eligibility
    }

    /// Whether a local service business can get it at all (its
    /// `eligibility` doesn't start with "not").
    public var isEligible: Bool {
        !eligibility.hasPrefix("not")
    }

    /// What `node` lacks for this feature: missing required properties and
    /// unmet one-of groups (`.required`), missing recommended ones
    /// (`.recommended`).
    public func issues(
        _ node: OrderedJSON
    ) -> [Issue] {
        var out: [Issue] = []
        for path in required where !Self.has(node, path) {
            out.append(.init(level: .required, property: path, feature: feature))
        }
        for group in oneOf where !group.contains(where: { Self.has(node, $0) }) {
            out.append(.init(level: .required, property: group.joined(separator: " or "), feature: feature))
        }
        for path in recommended where !Self.has(node, path) {
            out.append(.init(level: .recommended, property: path, feature: feature))
        }
        if type == "LocalBusiness" {
            out += Self.localBusinessForms(node).map { .init(level: .recommended, property: $0, feature: feature) }
        }
        return out
    }

    public struct Issue:
        Sendable,
        Hashable
    {
        public enum Level: String, Sendable, Hashable {
            case required
            case recommended
        }

        public let level: Level
        public let property: String
        public let feature: String
    }

    /// The forms Google asks of a local business's values, as what is
    /// missing: coordinates to 5 decimals, a price range under 100
    /// characters. Numbers render in their shortest form, so 4 decimals may
    /// be 5 with a zero at the end and pass.
    static func localBusinessForms(
        _ node: OrderedJSON
    ) -> [String] {
        var out: [String] = []
        for key in ["latitude", "longitude"] {
            guard let text = node["geo"]?[key]?.scalarText else { continue }
            let decimals = text.split(separator: ".", omittingEmptySubsequences: false).dropFirst().first?.count ?? 0
            if decimals < 4 { out.append("geo.\(key) to 5 decimals (\(text))") }
        }
        if let range = node["priceRange"]?.scalarText, range.count >= 100 {
            out.append("priceRange under 100 characters (\(range.count))")
        }
        return out
    }

    /// Whether the dotted `path` resolves in `node` (through arrays: any
    /// element).
    static func has(
        _ node: OrderedJSON,
        _ path: String
    ) -> Bool {
        let parts = path.split(separator: ".").map(String.init)
        func resolve(_ value: OrderedJSON, _ rest: ArraySlice<String>) -> Bool {
            guard let first = rest.first else {
                if case .null = value { return false }
                if case .string(let text) = value { return !text.isEmpty }
                if case .array(let items) = value { return !items.isEmpty }
                return true
            }
            if case .array(let items) = value {
                return items.contains { resolve($0, rest) }
            }
            guard let next = value[first] else { return false }
            return resolve(next, rest.dropFirst())
        }
        return resolve(node, parts[...])
    }
}

public extension RichResult {
    static let base = "https://developers.google.com/search/docs/appearance/structured-data/"

    /// The features this library's types are used for (Google's docs as of
    /// 2026-12; see the research notes for eligibility).
    static let catalog: [RichResult] = [
        RichResult(
            type: "Organization",
            feature: "Organization",
            recommended: ["name", "url", "logo", "sameAs", "address", "telephone", "email", "description", "legalName", "foundingDate"],
            documentation: base + "organization",
            eligibility: "eligible on the home page (logo, knowledge panel)"
        ),
        RichResult(
            type: "LocalBusiness",
            feature: "Local business",
            required: ["name", "address"],
            recommended: ["url", "telephone", "geo", "openingHoursSpecification", "priceRange"],
            documentation: base + "local-business",
            eligibility: "eligible; use LocalBusiness itself (ProfessionalService is deprecated by schema.org)"
        ),
        RichResult(
            type: "WebSite",
            feature: "Site name",
            required: ["name", "url"],
            recommended: ["alternateName"],
            documentation: base + "site-names",
            eligibility: "eligible on each host's home page; no SearchAction (sitelinks search box removed 2024-11-29)"
        ),
        RichResult(
            type: "BreadcrumbList",
            feature: "Breadcrumb",
            required: ["itemListElement", "itemListElement.position", "itemListElement.name"],
            documentation: base + "breadcrumb",
            eligibility: "eligible (shown on desktop only since 2025-01-22)"
        ),
        RichResult(
            type: "ItemList",
            feature: "Carousel",
            required: ["itemListElement", "itemListElement.position"],
            oneOf: [["itemListElement.url", "itemListElement.item"]],
            documentation: base + "carousel",
            eligibility: "not for service pages: carousels cover Course, Movie, Recipe, Restaurant (and in the EEA beta LocalBusiness, Product, Event with 3+ items); valid markup otherwise"
        ),
        RichResult(
            type: "AggregateRating",
            feature: "Review snippet",
            required: ["itemReviewed", "ratingValue"],
            oneOf: [["ratingCount", "reviewCount"]],
            recommended: ["bestRating", "worstRating"],
            documentation: base + "review-snippet",
            eligibility: "not for a business's own reviews (self-serving) or reviews taken from another site (a Business Profile)"
        ),
        RichResult(
            type: "Review",
            feature: "Review snippet",
            required: ["author", "author.name", "itemReviewed", "reviewRating", "reviewRating.ratingValue"],
            recommended: ["datePublished", "reviewRating.bestRating"],
            documentation: base + "review-snippet",
            eligibility: "not for a business's own reviews or reviews taken from another site"
        ),
        RichResult(
            type: "Product",
            feature: "Product snippet",
            required: ["name"],
            oneOf: [["review", "aggregateRating", "offers"]],
            recommended: ["image", "description", "brand"],
            documentation: base + "product-snippet",
            eligibility: "single-product pages only; a list of products linking to other sellers isn't eligible"
        ),
        RichResult(
            type: "Article",
            feature: "Article",
            recommended: ["headline", "image", "author", "datePublished", "dateModified"],
            documentation: base + "article",
            eligibility: "eligible (articles, the knowledge base; a statistics page is an Article)"
        ),
        RichResult(
            type: "Event",
            feature: "Event",
            required: ["name", "startDate", "location", "location.name", "location.address"],
            recommended: ["description", "endDate", "eventStatus", "image", "offers", "organizer"],
            documentation: base + "event",
            eligibility: "only dated public sessions, one event per page"
        ),
        RichResult(
            type: "VideoObject",
            feature: "Video",
            required: ["name", "thumbnailUrl", "uploadDate"],
            recommended: ["contentUrl", "embedUrl", "description", "duration"],
            documentation: base + "video",
            eligibility: "eligible where a video can be watched on the page"
        ),
    ]

    /// The catalog entries for `node`'s types.
    static func features(
        for node: OrderedJSON
    ) -> [RichResult] {
        let types: [String]
        switch node["@type"] {
        case .string(let type)?: types = [type]
        case .array(let items)?: types = items.compactMap { if case .string(let type) = $0 { return type } else { return nil } }
        default: types = []
        }
        return catalog.filter { types.contains($0.type) }
    }
}
