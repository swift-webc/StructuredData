import Foundation
import StructuredData
import TestFlows

extension StructuredDataFlowSuite {
    static let orderedJSON = TestFlow(
        "ordered-json",
        title: "Objects keep their order, nil members drop, `<` can't end a script",
        tags: ["json"]
    ) {
        let value = OrderedJSON.members([("b", .string("</script>")), ("a", .number(1)), ("c", nil), ("d", .decimal(Decimal(45) / 10))])
        try Expect.equal(value.rendered(pretty: false), #"{"b":"\u003c/script>","a":1,"d":4.5}"#, "json.compact")
        try Expect.equal(value.keys, ["b", "a", "d"], "json.keys")
        return []
    }

    static let graph = TestFlow(
        "graph",
        title: "A graph names the organization once and refers to it by @id",
        tags: ["graph"]
    ) {
        let organization = Reference("https://example.org/#organization")
        let rendered = Graph([
            Organization(types: ["LocalBusiness", "ProfessionalService"], id: organization.id, name: "Example", url: "https://example.org/"),
            Person(id: "https://example.org/#person-a", name: "A", worksFor: organization),
            Service(name: "Training", provider: organization, offers: [Offer(price: Decimal(450), priceCurrency: "EUR")]),
        ]).rendered()
        try Expect.true(rendered.hasPrefix(#"{"@context":"https://schema.org","@graph":[{"@type":["LocalBusiness","ProfessionalService"],"@id":"https://example.org/#organization","name":"Example","url":"https://example.org/"}"#), "graph.organization-first")
        try Expect.true(rendered.contains(#""worksFor":{"@id":"https://example.org/#organization"}"#), "graph.reference")
        try Expect.true(rendered.contains(#""price":450,"priceCurrency":"EUR""#), "graph.offer")

        let person = Graph([
            Person(name: "A", affiliation: [Organization(id: "https://b.example/#organization", name: "B", url: "https://b.example/")]),
        ]).rendered()
        try Expect.true(person.contains(#""affiliation":[{"@type":"Organization","@id":"https://b.example/#organization","name":"B","url":"https://b.example/"}]"#), "person.affiliation")

        let business = Organization(
            types: ["LocalBusiness"],
            name: "Example",
            url: "https://example.org/",
            geo: GeoCoordinates(latitude: 52.648054, longitude: 4.786974),
            openingHours: [OpeningHoursSpecification(days: DayOfWeek.allCases, opens: "09:00", closes: "21:00")],
            priceRange: "€450-€600"
        )
        let local = business.json.rendered(pretty: false)
        try Expect.true(local.contains(#""geo":{"@type":"GeoCoordinates","latitude":52.648054,"longitude":4.786974}"#), "graph.geo")
        try Expect.true(local.contains(#""openingHoursSpecification":[{"@type":"OpeningHoursSpecification","dayOfWeek":["Monday","Tuesday","Wednesday","Thursday","Friday","Saturday","Sunday"],"opens":"09:00","closes":"21:00"}]"#), "graph.hours")
        try Expect.true(local.contains(#""priceRange":"€450-€600""#), "graph.price-range")
        let lacking = RichResult.features(for: business.json).flatMap { $0.issues(business.json) }.filter { $0.level == .recommended }.map(\.property)
        try Expect.equal(lacking, ["telephone"], "graph.local-business-recommended")
        return []
    }

    static let lists = TestFlow(
        "lists",
        title: "Breadcrumbs and item lists number their items from 1",
        tags: ["lists"]
    ) {
        let crumbs = BreadcrumbList(crumbs: [("Home", "https://example.org/"), ("Over ons", "https://example.org/over-ons/")]).json.rendered(pretty: false)
        try Expect.true(crumbs.contains(#"{"@type":"ListItem","position":2,"name":"Over ons","item":"https://example.org/over-ons/"}"#), "lists.breadcrumb")
        let list = ItemList(name: "Aanbod", urls: [("A", "https://example.org/a/"), ("B", "https://example.org/b/")]).json.rendered(pretty: false)
        try Expect.true(list.contains(#""numberOfItems":2"#) && list.contains(#""position":1,"name":"A","url":"https://example.org/a/""#), "lists.items")
        return []
    }

    static let richResults = TestFlow(
        "rich-results",
        title: "The catalog finds what a node lacks for its rich result",
        tags: ["rich-results"]
    ) {
        let rating = AggregateRating(itemReviewed: Reference("#org"), ratingValue: 5, reviewCount: 39).json
        let ratingIssues = RichResult.features(for: rating).flatMap { $0.issues(rating) }
        try Expect.equal(ratingIssues.filter { $0.level == .required }.count, 0, "rich.rating-complete")
        try Expect.true(ratingIssues.contains { $0.property == "bestRating" && $0.level == .recommended }, "rich.rating-recommended")

        let product = Product(name: "Lijn").json
        let productIssues = RichResult.features(for: product).flatMap { $0.issues(product) }
        try Expect.true(productIssues.contains { $0.level == .required && $0.property.contains("offers") }, "rich.product-one-of")

        let business = Organization(types: ["LocalBusiness"], name: "X", url: "https://x.example/").json
        try Expect.true(RichResult.features(for: business).flatMap { $0.issues(business) }.contains { $0.property == "address" && $0.level == .required }, "rich.business-address")

        func forms(_ latitude: Double, _ range: String) -> [String] {
            var place = Organization(types: ["LocalBusiness"], name: "X", url: "https://x.example/")
            place.geo = GeoCoordinates(latitude: latitude, longitude: 4.786974)
            place.priceRange = range
            return RichResult.features(for: place.json).flatMap { $0.issues(place.json) }.map(\.property)
                .filter { $0.hasPrefix("geo.") || $0.hasPrefix("priceRange") }
        }
        try Expect.equal(forms(52.648054, "€€"), [], "rich.business-forms")
        try Expect.equal(forms(52.64, String(repeating: "€", count: 100)).count, 2, "rich.business-forms-wrong")
        return []
    }

    static let parsing = TestFlow(
        "parse",
        title: "Rendered JSON-LD parses back to the same value, in order",
        tags: ["json"]
    ) {
        let graph = Graph([
            Organization(id: "https://example.org/#organization", name: "Ex \"ample\" <b>", url: "https://example.org/"),
            Service(name: "Training", offers: [Offer(price: Decimal(525) / 10, priceCurrency: "EUR")]),
        ])
        let text = graph.rendered()
        let parsed = try OrderedJSON.parse(text)
        try Expect.equal(parsed.rendered(pretty: false), text, "parse.round-trip")
        try Expect.equal(parsed.typedNodes.map(\.types), [["Organization"], ["Service"], ["Offer"]], "parse.typed-nodes")
        try Expect.equal(try OrderedJSON.parse(#"{"a":"\u00e9\ud83d\ude00","b":[1,-2.5e1]}"#).rendered(pretty: false), #"{"a":"é😀","b":[1,-25]}"#, "parse.escapes")
        try Expect.true((try? OrderedJSON.parse(#"{"a":1,}"#)) == nil, "parse.rejects-trailing-comma")
        return []
    }
}
