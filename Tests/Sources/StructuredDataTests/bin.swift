import TestFlows

@main
enum StructuredDataTestMain {
    static func main() async {
        await TestFlowCLI.run(StructuredDataFlowSuite.suite)
    }
}

enum StructuredDataFlowSuite {
    static let suite = TestSuite("structured-data", title: "StructuredData flows", tests: [
        orderedJSON,
        graph,
        lists,
        richResults,
        parsing,
    ])
}
