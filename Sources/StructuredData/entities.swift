import Foundation

// The schema.org types this library emits, each with the properties it
// uses, in a fixed order. What Google requires for a rich result is required
// by the initializer (`RichResult` names the documentation).

// MARK: - Organization and people

public struct Organization:
    SchemaNode
{
    /// `["LocalBusiness", "ProfessionalService"]`, or `["Organization"]`.
    public var types: [String]
    public var id: String?
    public var name: String
    public var url: String
    public var legalName: String?
    public var logo: String?
    public var description: String?
    public var email: String?
    public var telephone: String?
    public var address: PostalAddress?
    public var foundingDate: String?
    public var areaServed: [String]
    public var availableLanguage: [String]
    public var knowsAbout: [String]
    public var identifiers: [PropertyValue]
    public var founders: [Reference]
    public var sameAs: [String]
    public var hasMap: String?
    public var geo: GeoCoordinates?
    public var openingHours: [OpeningHoursSpecification]
    /// A price indication under 100 characters (`€450-€600`).
    public var priceRange: String?
    public var offerCatalog: OfferCatalog?

    public init(
        types: [String] = ["Organization"],
        id: String? = nil,
        name: String,
        url: String,
        legalName: String? = nil,
        logo: String? = nil,
        description: String? = nil,
        email: String? = nil,
        telephone: String? = nil,
        address: PostalAddress? = nil,
        foundingDate: String? = nil,
        areaServed: [String] = [],
        availableLanguage: [String] = [],
        knowsAbout: [String] = [],
        identifiers: [PropertyValue] = [],
        founders: [Reference] = [],
        sameAs: [String] = [],
        hasMap: String? = nil,
        geo: GeoCoordinates? = nil,
        openingHours: [OpeningHoursSpecification] = [],
        priceRange: String? = nil,
        offerCatalog: OfferCatalog? = nil
    ) {
        self.types = types
        self.id = id
        self.name = name
        self.url = url
        self.legalName = legalName
        self.logo = logo
        self.description = description
        self.email = email
        self.telephone = telephone
        self.address = address
        self.foundingDate = foundingDate
        self.areaServed = areaServed
        self.availableLanguage = availableLanguage
        self.knowsAbout = knowsAbout
        self.identifiers = identifiers
        self.founders = founders
        self.sameAs = sameAs
        self.hasMap = hasMap
        self.geo = geo
        self.openingHours = openingHours
        self.priceRange = priceRange
        self.offerCatalog = offerCatalog
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", .string(name)),
            ("legalName", legalName.map { .string($0) }),
            ("url", .string(url)),
            ("logo", logo.map { .string($0) }),
            ("description", description.map { .string($0) }),
            ("email", email.map { .string($0) }),
            ("telephone", telephone.map { .string($0) }),
            ("address", address?.json),
            ("foundingDate", foundingDate.map { .string($0) }),
            ("areaServed", .strings(areaServed)),
            ("availableLanguage", .strings(availableLanguage)),
            ("knowsAbout", .strings(knowsAbout)),
            ("identifier", identifiers.isEmpty ? nil : .array(identifiers.map(\.json))),
            ("founder", founders.isEmpty ? nil : .array(founders.map(\.json))),
            ("sameAs", .strings(sameAs)),
            ("hasMap", hasMap.map { .string($0) }),
            ("geo", geo?.json),
            ("openingHoursSpecification", openingHours.isEmpty ? nil : .array(openingHours.map(\.json))),
            ("priceRange", priceRange.map { .string($0) }),
            ("hasOfferCatalog", offerCatalog?.json),
        ]
    }
}

/// Where a place is: `geo` on a local business. Degrees as written
/// (`52.648054`), rendered in their shortest form.
public struct GeoCoordinates:
    SchemaNode
{
    public var types: [String] { ["GeoCoordinates"] }
    public var latitude: Double
    public var longitude: Double

    public init(
        latitude: Double,
        longitude: Double
    ) {
        self.latitude = latitude
        self.longitude = longitude
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("latitude", .degrees(latitude)),
            ("longitude", .degrees(longitude)),
        ]
    }
}

/// The days of the week, as schema.org names them.
public enum DayOfWeek:
    String,
    Sendable,
    Hashable,
    CaseIterable
{
    case monday = "Monday"
    case tuesday = "Tuesday"
    case wednesday = "Wednesday"
    case thursday = "Thursday"
    case friday = "Friday"
    case saturday = "Saturday"
    case sunday = "Sunday"
}

/// Hours on some days: `opens` and `closes` as `HH:MM`.
public struct OpeningHoursSpecification:
    SchemaNode
{
    public var types: [String] { ["OpeningHoursSpecification"] }
    public var days: [DayOfWeek]
    public var opens: String
    public var closes: String

    public init(
        days: [DayOfWeek],
        opens: String,
        closes: String
    ) {
        self.days = days
        self.opens = opens
        self.closes = closes
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("dayOfWeek", .array(days.map { .string($0.rawValue) })),
            ("opens", .string(opens)),
            ("closes", .string(closes)),
        ]
    }
}

public struct PostalAddress:
    SchemaNode
{
    public var types: [String] { ["PostalAddress"] }
    public var streetAddress: String
    public var postalCode: String
    public var addressLocality: String
    public var addressCountry: String

    public init(
        streetAddress: String,
        postalCode: String,
        addressLocality: String,
        addressCountry: String
    ) {
        self.streetAddress = streetAddress
        self.postalCode = postalCode
        self.addressLocality = addressLocality
        self.addressCountry = addressCountry
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("streetAddress", .string(streetAddress)),
            ("postalCode", .string(postalCode)),
            ("addressLocality", .string(addressLocality)),
            ("addressCountry", .string(addressCountry)),
        ]
    }
}

public struct PropertyValue:
    SchemaNode
{
    public var types: [String] { ["PropertyValue"] }
    public var propertyID: String
    public var value: String

    public init(
        propertyID: String,
        value: String
    ) {
        self.propertyID = propertyID
        self.value = value
    }

    public var properties: [(String, OrderedJSON?)] {
        [("propertyID", .string(propertyID)), ("value", .string(value))]
    }
}

public struct Person:
    SchemaNode
{
    public var types: [String] { ["Person"] }
    public var id: String?
    public var name: String
    public var jobTitle: String?
    public var description: String?
    public var image: String?
    public var worksFor: Reference?
    /// Organizations the person belongs to besides `worksFor`, each with
    /// its own name and address.
    public var affiliation: [Organization]
    public var sameAs: [String]

    public init(
        id: String? = nil,
        name: String,
        jobTitle: String? = nil,
        description: String? = nil,
        image: String? = nil,
        worksFor: Reference? = nil,
        affiliation: [Organization] = [],
        sameAs: [String] = []
    ) {
        self.id = id
        self.name = name
        self.jobTitle = jobTitle
        self.description = description
        self.image = image
        self.worksFor = worksFor
        self.affiliation = affiliation
        self.sameAs = sameAs
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", .string(name)),
            ("jobTitle", jobTitle.map { .string($0) }),
            ("description", description.map { .string($0) }),
            ("image", image.map { .string($0) }),
            ("worksFor", worksFor?.json),
            ("affiliation", affiliation.isEmpty ? nil : .array(affiliation.map(\.json))),
            ("sameAs", .strings(sameAs)),
        ]
    }
}

// MARK: - Services and offers

public struct Service:
    SchemaNode
{
    public var types: [String] { ["Service"] }
    public var id: String?
    public var name: String
    public var description: String?
    public var url: String?
    public var provider: Reference?
    public var serviceType: String?
    public var areaServed: [String]
    public var offers: [Offer]

    public init(
        id: String? = nil,
        name: String,
        description: String? = nil,
        url: String? = nil,
        provider: Reference? = nil,
        serviceType: String? = nil,
        areaServed: [String] = [],
        offers: [Offer] = []
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.url = url
        self.provider = provider
        self.serviceType = serviceType
        self.areaServed = areaServed
        self.offers = offers
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", .string(name)),
            ("description", description.map { .string($0) }),
            ("url", url.map { .string($0) }),
            ("provider", provider?.json),
            ("serviceType", serviceType.map { .string($0) }),
            ("areaServed", .strings(areaServed)),
            ("offers", offers.isEmpty ? nil : .array(offers.map(\.json))),
        ]
    }
}

public struct Offer:
    SchemaNode
{
    public var types: [String] { ["Offer"] }
    public var name: String?
    public var description: String?
    public var itemOffered: (any SchemaNode)?
    public var price: Decimal?
    public var priceCurrency: String?
    public var url: String?

    public init(
        name: String? = nil,
        description: String? = nil,
        itemOffered: (any SchemaNode)? = nil,
        price: Decimal? = nil,
        priceCurrency: String? = nil,
        url: String? = nil
    ) {
        self.name = name
        self.description = description
        self.itemOffered = itemOffered
        self.price = price
        self.priceCurrency = priceCurrency
        self.url = url
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", name.map { .string($0) }),
            ("description", description.map { .string($0) }),
            ("itemOffered", itemOffered?.json),
            ("price", price.map { .decimal($0) }),
            ("priceCurrency", priceCurrency.map { .string($0) }),
            ("url", url.map { .string($0) }),
        ]
    }
}

public struct OfferCatalog:
    SchemaNode
{
    public var types: [String] { ["OfferCatalog"] }
    public var name: String
    public var offers: [Offer]

    public init(
        name: String,
        offers: [Offer]
    ) {
        self.name = name
        self.offers = offers
    }

    public var properties: [(String, OrderedJSON?)] {
        [("name", .string(name)), ("itemListElement", .array(offers.map(\.json)))]
    }
}

// MARK: - Lists and breadcrumbs

/// One entry of an `ItemList` or a `BreadcrumbList`: a position and either a
/// URL (Google's summary-page list) or a name with its item.
public struct ListItem:
    SchemaNode
{
    public var types: [String] { ["ListItem"] }
    public var position: Int
    public var name: String?
    public var url: String?
    public var item: OrderedJSON?

    public init(
        position: Int,
        name: String? = nil,
        url: String? = nil,
        item: OrderedJSON? = nil
    ) {
        self.position = position
        self.name = name
        self.url = url
        self.item = item
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("position", .number(position)),
            ("name", name.map { .string($0) }),
            ("url", url.map { .string($0) }),
            ("item", item),
        ]
    }
}

/// A list of pages (a summary page: each item a URL to its own page), or of
/// entities on one page (`item`).
public struct ItemList:
    SchemaNode
{
    public var types: [String] { ["ItemList"] }
    public var id: String?
    public var name: String?
    public var items: [ListItem]

    public init(
        id: String? = nil,
        name: String? = nil,
        items: [ListItem]
    ) {
        self.id = id
        self.name = name
        self.items = items
    }

    /// Pages by URL, positions from 1.
    public init(
        id: String? = nil,
        name: String? = nil,
        urls: [(name: String, url: String)]
    ) {
        self.init(
            id: id,
            name: name,
            items: urls.enumerated().map { ListItem(position: $0.offset + 1, name: $0.element.name, url: $0.element.url) }
        )
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", name.map { .string($0) }),
            ("numberOfItems", .number(items.count)),
            ("itemListElement", .array(items.map(\.json))),
        ]
    }
}

/// The trail to a page: each crumb a name and its URL, the page last.
public struct BreadcrumbList:
    SchemaNode
{
    public var types: [String] { ["BreadcrumbList"] }
    public var id: String?
    public var crumbs: [(name: String, url: String)]

    public init(
        id: String? = nil,
        crumbs: [(name: String, url: String)]
    ) {
        self.id = id
        self.crumbs = crumbs
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("itemListElement", .array(crumbs.enumerated().map { index, crumb in
                ListItem(position: index + 1, name: crumb.name, item: .string(crumb.url)).json
            })),
        ]
    }
}

// MARK: - Web site

/// A host's site as a whole, on its home page: Google reads the site name in
/// results from it. A subdomain is a site of its own.
public struct WebSite:
    SchemaNode
{
    public var types: [String] { ["WebSite"] }
    public var id: String?
    public var name: String
    /// The home page.
    public var url: String
    public var alternateName: String?
    public var inLanguage: String?
    public var publisher: Reference?

    public init(
        id: String? = nil,
        name: String,
        url: String,
        alternateName: String? = nil,
        inLanguage: String? = nil,
        publisher: Reference? = nil
    ) {
        self.id = id
        self.name = name
        self.url = url
        self.alternateName = alternateName
        self.inLanguage = inLanguage
        self.publisher = publisher
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", .string(name)),
            ("url", .string(url)),
            ("alternateName", alternateName.map { .string($0) }),
            ("inLanguage", inLanguage.map { .string($0) }),
            ("publisher", publisher?.json),
        ]
    }
}

// MARK: - Ratings and reviews

public struct Rating:
    SchemaNode
{
    public var types: [String] { ["Rating"] }
    public var ratingValue: Decimal
    public var bestRating: Decimal?
    public var worstRating: Decimal?

    public init(
        ratingValue: Decimal,
        bestRating: Decimal? = nil,
        worstRating: Decimal? = nil
    ) {
        self.ratingValue = ratingValue
        self.bestRating = bestRating
        self.worstRating = worstRating
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("ratingValue", .decimal(ratingValue)),
            ("bestRating", bestRating.map { .decimal($0) }),
            ("worstRating", worstRating.map { .decimal($0) }),
        ]
    }
}

public struct AggregateRating:
    SchemaNode
{
    public var types: [String] { ["AggregateRating"] }
    public var itemReviewed: Reference
    public var ratingValue: Decimal
    public var reviewCount: Int
    public var bestRating: Decimal?
    public var worstRating: Decimal?

    public init(
        itemReviewed: Reference,
        ratingValue: Decimal,
        reviewCount: Int,
        bestRating: Decimal? = nil,
        worstRating: Decimal? = nil
    ) {
        self.itemReviewed = itemReviewed
        self.ratingValue = ratingValue
        self.reviewCount = reviewCount
        self.bestRating = bestRating
        self.worstRating = worstRating
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("itemReviewed", itemReviewed.json),
            ("ratingValue", .decimal(ratingValue)),
            ("reviewCount", .number(reviewCount)),
            ("bestRating", bestRating.map { .decimal($0) }),
            ("worstRating", worstRating.map { .decimal($0) }),
        ]
    }
}

public struct Review:
    SchemaNode
{
    public var types: [String] { ["Review"] }
    public var itemReviewed: Reference
    /// The reviewer's name (`Person`).
    public var author: String
    public var reviewRating: Rating?
    public var reviewBody: String?
    public var datePublished: String?

    public init(
        itemReviewed: Reference,
        author: String,
        reviewRating: Rating? = nil,
        reviewBody: String? = nil,
        datePublished: String? = nil
    ) {
        self.itemReviewed = itemReviewed
        self.author = author
        self.reviewRating = reviewRating
        self.reviewBody = reviewBody
        self.datePublished = datePublished
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("itemReviewed", itemReviewed.json),
            ("author", .object([("@type", .string("Person")), ("name", .string(author))])),
            ("reviewRating", reviewRating?.json),
            ("reviewBody", reviewBody.map { .string($0) }),
            ("datePublished", datePublished.map { .string($0) }),
        ]
    }
}

// MARK: - Products and articles

public struct Product:
    SchemaNode
{
    public var types: [String] { ["Product"] }
    public var name: String
    public var description: String?
    public var image: [String]
    public var url: String?
    public var brand: String?

    public init(
        name: String,
        description: String? = nil,
        image: [String] = [],
        url: String? = nil,
        brand: String? = nil
    ) {
        self.name = name
        self.description = description
        self.image = image
        self.url = url
        self.brand = brand
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("name", .string(name)),
            ("description", description.map { .string($0) }),
            ("image", .strings(image)),
            ("url", url.map { .string($0) }),
            ("brand", brand.map { .object([("@type", .string("Brand")), ("name", .string($0))]) }),
        ]
    }
}

public struct Article:
    SchemaNode
{
    public var types: [String]
    public var id: String?
    public var headline: String
    public var description: String?
    public var url: String?
    public var image: [String]
    public var author: Reference?
    public var publisher: Reference?
    public var datePublished: String?
    public var dateModified: String?

    public init(
        types: [String] = ["Article"],
        id: String? = nil,
        headline: String,
        description: String? = nil,
        url: String? = nil,
        image: [String] = [],
        author: Reference? = nil,
        publisher: Reference? = nil,
        datePublished: String? = nil,
        dateModified: String? = nil
    ) {
        self.types = types
        self.id = id
        self.headline = headline
        self.description = description
        self.url = url
        self.image = image
        self.author = author
        self.publisher = publisher
        self.datePublished = datePublished
        self.dateModified = dateModified
    }

    public var properties: [(String, OrderedJSON?)] {
        [
            ("headline", .string(headline)),
            ("description", description.map { .string($0) }),
            ("url", url.map { .string($0) }),
            ("image", .strings(image)),
            ("author", author?.json),
            ("publisher", publisher?.json),
            ("datePublished", datePublished.map { .string($0) }),
            ("dateModified", dateModified.map { .string($0) }),
        ]
    }
}

extension OrderedJSON {
    /// A coordinate as its shortest description (`52.648054`, not the
    /// binary expansion `Decimal(Double)` gives).
    static func degrees(
        _ value: Double
    ) -> OrderedJSON {
        Decimal(string: String(value)).map(OrderedJSON.decimal) ?? .decimal(Decimal(value))
    }
}
