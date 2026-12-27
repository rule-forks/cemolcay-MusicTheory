internal import Pitch

extension Int {
    init(_ value: Integer) {
        guard let exact = value.exactly(Int.self) else { preconditionFailure("A number of music theory passes the range of Int") }
        self = exact
    }
}
