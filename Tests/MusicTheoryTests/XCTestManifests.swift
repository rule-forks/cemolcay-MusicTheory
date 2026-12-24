import XCTest

#if !canImport(ObjectiveC)
public func allTests() -> [XCTestCaseEntry] {
    return [
        testCase([(String, (MusicTheoryTests) -> () throws -> Void)]()),
    ]
}
#endif
