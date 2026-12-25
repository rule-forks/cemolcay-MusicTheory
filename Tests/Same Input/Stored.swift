import Foundation
import MusicTheory

enum Stored {
    static func text(_ value: some Encodable) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.nonConformingFloatEncodingStrategy = .convertToString(positiveInfinity: "inf", negativeInfinity: "-inf", nan: "nan")
        let data = try encoder.encode(value)
        let object = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
        let sorted = try JSONSerialization.data(withJSONObject: ordered(object), options: [.sortedKeys, .fragmentsAllowed])
        return String(decoding: sorted, as: UTF8.self)
    }

    private static func ordered(_ object: Any) -> Any {
        if let list = object as? [Any] { return list.map(ordered) }
        guard let record = object as? [String: Any] else { return object }
        var result: [String: Any] = [:]
        for (key, value) in record {
            if key == "components", let numbers = value as? [Int] {
                result[key] = numbers.sorted()
            } else {
                result[key] = ordered(value)
            }
        }
        return result
    }

    static func written(_ input: Input) throws -> String {
        var lines: [String] = []
        lines.append(try text([input.root, input.otherRoot]))
        lines.append(try text([input.pitch, input.otherPitch]))
        lines.append(try text(input.intervals.compactMap { Interval(quality: $0.quality, degree: $0.degree) }))
        lines.append(try text(Chord(type: Reading.chordTypes[input.chordType], root: input.root, bass: input.otherRoot, inversion: input.inversion)))
        let type = ScaleType.allScales[input.scale]
        lines.append(try text(type))
        lines.append(try text(Scale(type: type, root: input.root)))
        let value = NoteValue(type: NoteValueType.all[input.noteType], modifier: input.modifier)
        lines.append(try text(value))
        lines.append(try text(Tempo(timeSignature: TimeSignature(beats: input.beats, beatUnit: input.beatUnit), bpm: input.bpm)))
        lines.append(try text(input.components))
        lines.append(try text(input.letter))
        lines.append(try text(input.quality))
        return lines.joined(separator: "\n")
    }

    static func forms(_ random: inout Random) -> [String] {
        [
            interval(&random),
            "[\((0..<random.number(0...4)).map { _ in interval(&random) }.joined(separator: ","))]",
            noteName(&random),
            "{\"noteName\":\(noteName(&random)),\"octave\":\(random.number(-3...11))}",
            "{\"type\":{\"components\":\(components(&random))},\"root\":\(noteName(&random)),\"inversion\":\(random.number(0...4))}",
            "{\"description\":\"d\",\"intervals\":[\((0..<random.number(0...5)).map { _ in interval(&random) }.joined(separator: ","))]}",
            "{\"bpm\":\(random.number(1...300)),\"timeSignature\":{\"beats\":\(random.number(0...12)),\"beatUnit\":\(random.number(0...16))}}",
            "{\"modifier\":{\"\(random.pick(["default", "dotted", "doubleDotted", "triplet", "quintuplet", "septuplet", "none"]))\":{}},\"type\":{\"rate\":\(random.pick(["0.25", "1", "0", "-2", "1e400"])),\"description\":\"r\"}}",
        ].map { random.chance(12) ? broken($0, &random) : $0 }
    }

    private static func components(_ random: inout Random) -> String {
        "\((0..<random.number(0...5)).map { _ in random.number(0...22) })"
    }

    private static func noteName(_ random: inout Random) -> String {
        let accidental = "\"accidental\":{\"semitones\":\(random.number(-3...3))}"
        switch random.number(0...4) {
        case 0: return "{\(accidental),\"type\":\(random.number(-1...12))}"
        case 1: return "{\(accidental),\"letter\":\(random.number(-1...7)),\"type\":\(random.number(0...11))}"
        default: return "{\(accidental),\"letter\":\(random.number(0...6))}"
        }
    }

    private static func interval(_ random: inout Random) -> String {
        let quality = random.number(-4...5)
        let degree = random.chance(85) ? random.number(1...15) : random.pick([-1, 0, 16, 22, 29, 50])
        guard random.chance(55) else { return "{\"quality\":\(quality),\"degree\":\(degree)}" }
        let semitones = random.chance(90) ? random.number(-3...30) : random.pick([-24, 36, 48, 100])
        return "{\"quality\":\(quality),\"degree\":\(degree),\"semitones\":\(semitones)}"
    }

    private static func broken(_ text: String, _ random: inout Random) -> String {
        var scalars = Array(text.unicodeScalars)
        let place = random.number(0...(scalars.count - 1))
        switch random.number(0...2) {
        case 0: scalars.remove(at: place)
        case 1: scalars[place] = random.pick(["0", "9", "-", "\"", "x", "{", "}", ",", "."] as [Unicode.Scalar])
        default: scalars.removeSubrange(place...)
        }
        var result = String.UnicodeScalarView()
        result.append(contentsOf: scalars)
        return String(result)
    }

    static func decoded<Value: Decodable>(_ type: Value.Type, _ text: String, _ show: (Value) -> String) -> String {
        do {
            return show(try JSONDecoder().decode(type, from: Data(text.utf8)))
        } catch DecodingError.dataCorrupted(let context) {
            return "corrupted at \(context.codingPath.map(\.stringValue)): \(context.debugDescription)"
        } catch DecodingError.keyNotFound(let key, let context) {
            return "no key \(key.stringValue) at \(context.codingPath.map(\.stringValue))"
        } catch DecodingError.typeMismatch(_, let context) {
            return "wrong type at \(context.codingPath.map(\.stringValue))"
        } catch DecodingError.valueNotFound(_, let context) {
            return "no value at \(context.codingPath.map(\.stringValue))"
        } catch {
            return "refused"
        }
    }

    static func read(_ input: Input) -> String {
        let forms = input.forms
        return [
            decoded(Interval.self, forms[0], Reading.interval),
            decoded([Interval].self, forms[1]) { "\($0.map(Reading.interval))" },
            decoded(NoteName.self, forms[2]) { "\($0.letter.rawValue) \($0.accidental.semitones)" },
            decoded(Pitch.self, forms[3], Reading.pitch),
            decoded(Chord.self, forms[4]) { "\(Reading.chord($0.type)) \($0.root) \($0.inversion) \($0.bass?.description ?? "none")" },
            decoded(ScaleType.self, forms[5]) { "\($0.description) \($0.intervals.map(Reading.interval))" },
            decoded(Tempo.self, forms[6]) { "\($0)" },
            decoded(NoteValue.self, forms[7]) { "\($0) \($0.rate)" },
        ].joined(separator: "\n")
    }
}
