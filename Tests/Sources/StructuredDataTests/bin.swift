import TestFlows

@main
enum StructuredDataTestMain {
    static func main() async {
        await TestFlowCLI.run(
            suite: StructuredDataFlowSuite.self
        )
    }
}

enum StructuredDataFlowSuite: TestFlowRegistry {
    static let title = "StructuredData flows"

    static let flows: [TestFlow] = [
        orderedJSON,
        graph,
        lists,
        richResults,
        parsing,
    ]
}
