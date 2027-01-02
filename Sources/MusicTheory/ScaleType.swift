//
//  ScaleType.swift
//  MusicTheory
//
//  Created by Cem Olcay on 1/16/22.
//  Copyright © 2022 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Pitch

public struct ScaleType: Codable, Hashable, CustomStringConvertible, Sendable {
    public let intervals: [Interval]

    public let description: String

    public init(intervals: [Interval], description: String) {
        self.intervals = intervals
        self.description = description
    }
}

extension ScaleType {
    public static func == (lhs: ScaleType, rhs: ScaleType) -> Bool {
        return lhs.intervals == rhs.intervals
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(intervals)
    }

    private enum CodingKeys: String, CodingKey {
        case intervals
        case description
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let description = try container.decode(String.self, forKey: .description)
        let records = try container.decode([Interval.StoredRecord].self, forKey: .intervals)
        let decoded = Interval.decode(records)
        var intervals = [Interval]()
        for (index, interval) in decoded.enumerated() {
            guard let interval else {
                throw DecodingError.dataCorrupted(
                    .init(
                        codingPath: container.codingPath + [CodingKeys.intervals],
                        debugDescription: "Cannot make an interval from \(records[index]) in scale \"\(description)\"."
                    )
                )
            }
            intervals.append(interval)
        }
        self.init(intervals: intervals, description: description)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(intervals, forKey: .intervals)
        try container.encode(description, forKey: .description)
    }
}

extension ScaleType {

    public static let major = ScaleType(.major, description: "Major")
    public static let dorian = ScaleType(.dorian, description: "Dorian")
    public static let phrygian = ScaleType(.phrygian, description: "Phrygian")
    public static let lydian = ScaleType(.lydian, description: "Lydian")
    public static let mixolydian = ScaleType(.mixolydian, description: "Mixolydian")
    public static let minor = ScaleType(.minor(.natural), description: "Minor")
    public static let locrian = ScaleType(.locrian, description: "Locrian")

    public static let harmonicMinor = ScaleType(.minor(.harmonic), description: "Harmonic Minor")
    public static let melodicMinor = ScaleType(.minor(.melodic), description: "Melodic Minor")
    public static let harmonicMajor = ScaleType(intervals: [.P1, .M2, .M3, .P4, .P5, .m6, .M7], description: "Harmonic Major")

    public static let lydianDominant = ScaleType(intervals: [.P1, .M2, .M3, .A4, .P5, .M6, .m7], description: "Lydian Dominant")
    public static let altered = ScaleType(intervals: [.P1, .m2, .m3, .d4, .d5, .m6, .m7], description: "Altered")
    public static let phrygianDominant = ScaleType(intervals: [.P1, .m2, .M3, .P4, .P5, .m6, .m7], description: "Phrygian Dominant")

    public static let pentatonicMajor = ScaleType(.pentatonic(.major), description: "Pentatonic Major")
    public static let pentatonicMinor = ScaleType(.pentatonic(.minor), description: "Pentatonic Minor")
    public static let pentatonicBlues = ScaleType(intervals: [.P1, .m3, .P4, .A4, .P5, .m7], description: "Pentatonic Blues")

    public static let wholeTone = ScaleType(intervals: [.P1, .M2, .M3, .A4, .m6, .m7], description: "Whole Tone")
    public static let diminished = ScaleType(intervals: [.P1, .M2, .m3, .P4, .d5, .m6, .M6, .M7], description: "Diminished")
    public static let chromatic = ScaleType(intervals: [.P1, .m2, .M2, .m3, .M3, .P4, .d5, .P5, .m6, .M6, .m7, .M7], description: "Chromatic")

    public static let hirajoshi = ScaleType(intervals: [.P1, .M2, .m3, .P5, .m6], description: "Hirajoshi")
    public static let sakura = ScaleType(intervals: [.P1, .m2, .P4, .P5, .m6], description: "Sakura")
    public static let insen = ScaleType(intervals: [.P1, .m2, .P4, .P5, .m7], description: "Insen")
    public static let iwato = ScaleType(intervals: [.P1, .m2, .P4, .d5, .m7], description: "Iwato")
    public static let kumoi = ScaleType(intervals: [.P1, .M2, .m3, .P5, .M6], description: "Kumoi")
    public static let yo = ScaleType(intervals: [.P1, .M2, .P4, .P5, .M6], description: "Yo")
    public static let ryukyu = ScaleType(intervals: [.P1, .M3, .P4, .P5, .M7], description: "Ryukyu")
    public static let ichikosucho = ScaleType(intervals: [.P1, .M2, .M3, .P4, .A4, .P5, .M6, .M7], description: "Ichikosucho")
    public static let taishikicho = ScaleType(intervals: [.P1, .M2, .M3, .P4, .A4, .P5, .M6, .m7, .M7], description: "Taishikicho")

    public static var akebono: ScaleType { .kumoi }
    public static var honKumoiJoshi: ScaleType { .sakura }
    public static var kokinJoshi: ScaleType { .insen }
    public static var ritsu: ScaleType { .yo }
    public static var okinawan: ScaleType { .ryukyu }

    public static let pelog = ScaleType(intervals: [.P1, .m2, .m3, .P5, .m6], description: "Pelog")
    public static let chinese = ScaleType(intervals: [.P1, .M3, .A4, .P5, .M7], description: "Chinese")
    public static let doubleHarmonic = ScaleType(intervals: [.P1, .m2, .M3, .P4, .P5, .m6, .M7], description: "Double Harmonic")
    public static let hungarianMinor = ScaleType(intervals: [.P1, .M2, .m3, .A4, .P5, .m6, .M7], description: "Hungarian Minor")
    public static let hungarianMajor = ScaleType(intervals: [.P1, .A2, .M3, .A4, .P5, .M6, .m7], description: "Hungarian Major")
    public static let neapolitanMajor = ScaleType(intervals: [.P1, .m2, .m3, .P4, .P5, .M6, .M7], description: "Neapolitan Major")
    public static let neapolitanMinor = ScaleType(intervals: [.P1, .m2, .m3, .P4, .P5, .m6, .M7], description: "Neapolitan Minor")
    public static let persian = ScaleType(intervals: [.P1, .m2, .M3, .P4, .d5, .m6, .M7], description: "Persian")
    public static let enigmatic = ScaleType(intervals: [.P1, .m2, .M3, .A4, .A5, .A6, .M7], description: "Enigmatic")
    public static let ukrainianDorian = ScaleType(intervals: [.P1, .M2, .m3, .A4, .P5, .M6, .m7], description: "Ukrainian Dorian")
    public static let istrian = ScaleType(intervals: [.P1, .m2, .m3, .d4, .d5, .P5], description: "Istrian")

    public static var balinese: ScaleType { .pelog }
    public static var byzantine: ScaleType { .doubleHarmonic }
    public static var flamenco: ScaleType { .doubleHarmonic }
    public static var gypsyMinor: ScaleType { .hungarianMinor }
    public static var algerian: ScaleType { .hungarianMinor }
    public static var romanianMinor: ScaleType { .ukrainianDorian }
    public static var dorianSharp4: ScaleType { .ukrainianDorian }

    public static let halfWholeDiminished = ScaleType(intervals: [.P1, .m2, .m3, .M3, .A4, .P5, .M6, .m7], description: "Half-Whole Diminished")
    public static let augmented = ScaleType(intervals: [.P1, .m3, .M3, .P5, .m6, .M7], description: "Augmented")
    public static let bebopDominant = ScaleType(intervals: [.P1, .M2, .M3, .P4, .P5, .M6, .m7, .M7], description: "Bebop Dominant")
    public static let bebopMajor = ScaleType(intervals: [.P1, .M2, .M3, .P4, .P5, .m6, .M6, .M7], description: "Bebop Major")
    public static let bebopDorian = ScaleType(intervals: [.P1, .M2, .m3, .M3, .P4, .P5, .M6, .m7], description: "Bebop Dorian")
    public static let bebopMelodicMinor = ScaleType(intervals: [.P1, .M2, .m3, .P4, .P5, .m6, .M6, .M7], description: "Bebop Melodic Minor")
    public static let bluesMajor = ScaleType(intervals: [.P1, .M2, .m3, .M3, .P5, .M6], description: "Blues Major")
    public static let pentatonicNeutral = ScaleType(intervals: [.P1, .M2, .P4, .P5, .m7], description: "Pentatonic Neutral")
    public static let prometheus = ScaleType(intervals: [.P1, .M2, .M3, .A4, .M6, .m7], description: "Prometheus")
    public static let tritoneScale = ScaleType(intervals: [.P1, .m2, .M3, .d5, .P5, .m7], description: "Tritone")
    public static let sixToneSymmetrical = ScaleType(intervals: [.P1, .m2, .M3, .P4, .m6, .M6], description: "Six Tone Symmetrical")

    public static var dominantDiminished: ScaleType { .halfWholeDiminished }
    public static var wholeHalfDiminished: ScaleType { .diminished }
    public static var egyptian: ScaleType { .pentatonicNeutral }

    public static let dorianFlat2 = ScaleType(intervals: [.P1, .m2, .m3, .P4, .P5, .M6, .m7], description: "Dorian b2")
    public static let lydianAugmented = ScaleType(intervals: [.P1, .M2, .M3, .A4, .A5, .M6, .M7], description: "Lydian Augmented")
    public static let mixolydianFlat6 = ScaleType(intervals: [.P1, .M2, .M3, .P4, .P5, .m6, .m7], description: "Mixolydian b6")
    public static let locrianNatural2 = ScaleType(intervals: [.P1, .M2, .m3, .P4, .d5, .m6, .m7], description: "Locrian Natural 2")

    public static var hindu: ScaleType { .mixolydianFlat6 }
    public static var halfDiminishedScale: ScaleType { .locrianNatural2 }

    public static let locrianNatural6 = ScaleType(intervals: [.P1, .m2, .m3, .P4, .d5, .M6, .m7], description: "Locrian Natural 6")
    public static let ionianAugmented = ScaleType(intervals: [.P1, .M2, .M3, .P4, .A5, .M6, .M7], description: "Ionian Augmented")
    public static let lydianSharp2 = ScaleType(intervals: [.P1, .A2, .M3, .A4, .P5, .M6, .M7], description: "Lydian #2")
    public static let alteredDiminished = ScaleType(intervals: [.P1, .m2, .m3, .d4, .d5, .m6, .d7], description: "Altered Diminished")

    public static let dorianFlat5 = ScaleType(intervals: [.P1, .M2, .m3, .P4, .d5, .M6, .m7], description: "Dorian b5")
    public static let lydianFlat3 = ScaleType(intervals: [.P1, .M2, .m3, .A4, .P5, .M6, .M7], description: "Lydian b3")
    public static let mixolydianFlat2 = ScaleType(intervals: [.P1, .m2, .M3, .P4, .P5, .M6, .m7], description: "Mixolydian b2")

    public static var ionian: ScaleType { .major }
    public static var aeolian: ScaleType { .minor }
    public static var naturalMinor: ScaleType { .minor }
    public static var lydianFlat7: ScaleType { .lydianDominant }
    public static var phrygianMajor: ScaleType { .phrygianDominant }
    public static var whole: ScaleType { .wholeTone }
    public static var wholeDiminished: ScaleType { .diminished }

    public static var allScales: [ScaleType] {
        [
            major, minor, dorian, phrygian, lydian, mixolydian, locrian,
            harmonicMinor, melodicMinor, harmonicMajor, lydianDominant, altered, phrygianDominant,
            pentatonicMajor, pentatonicMinor, pentatonicBlues, wholeTone, diminished, chromatic,
            hirajoshi, sakura, insen, iwato, kumoi, yo, ryukyu, ichikosucho, taishikicho,
            pelog, chinese, doubleHarmonic, hungarianMinor, hungarianMajor, neapolitanMajor,
            neapolitanMinor, persian, enigmatic, ukrainianDorian, istrian,
            halfWholeDiminished, augmented, bebopDominant, bebopMajor, bebopDorian,
            bebopMelodicMinor, bluesMajor, pentatonicNeutral, prometheus, tritoneScale,
            sixToneSymmetrical,
            dorianFlat2, lydianAugmented, mixolydianFlat6, locrianNatural2,
            locrianNatural6, ionianAugmented, lydianSharp2, alteredDiminished,
            dorianFlat5, lydianFlat3, mixolydianFlat2,
        ]
    }
}

extension ScaleType {
    private init(_ kind: Pitch::Pitch.Scale.Kind, description: String) {
        self.init(intervals: kind.intervals.map(Interval.init(unchecked:)), description: description)
    }
}
