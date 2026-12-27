#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import MusicTheory
    import Testing

    extension Allocations {
        @Test
        func `the stored forms write themselves`() {
            Self.write(Interval.M9, as: "Interval.encode(to:)")
            Self.write(NoteName(letter: .f, accidental: .sharp), as: "NoteName.encode(to:)")
            Self.write(ScaleType.major, as: "ScaleType.encode(to:)")
        }

        @Test
        func `the stored forms read themselves back`() {
            Self.read(Interval.M9, as: "Interval.init(from:)")
            Self.read(NoteName(letter: .f, accidental: .sharp), as: "NoteName.init(from:)")
            Self.read(ScaleType.major, as: "ScaleType.init(from:)")
        }

        // CEILING: the encoder allocates its storage and the bytes it returns; the fork is held to the original's count.
        static func write<Value: Encodable>(_ value: Value, as call: String) {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys
            Self.record(call, expected: 0) {
                do {
                    Benchmark.consume(try encoder.encode(value))
                } catch {
                }
            }
        }

        // CEILING: the decoder allocates its storage and the value's arrays; the fork is held to the original's count.
        static func read<Value: Codable>(_ value: Value, as call: String) {
            let decoder = JSONDecoder()
            do {
                let data = try JSONEncoder().encode(value)
                Self.record(call, expected: 0) {
                    do {
                        Benchmark.consume(try decoder.decode(Value.self, from: data))
                    } catch {
                    }
                }
            } catch {
            }
        }
    }
#endif
