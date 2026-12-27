//
//  NoteName.swift
//  MusicTheory
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Pitch

public struct NoteName: Hashable, Codable, Comparable,
    ExpressibleByStringLiteral, CustomStringConvertible, Sendable
{
    public let letter: LetterName

    public let accidental: Accidental

    public init(letter: LetterName, accidental: Accidental = .natural) {
        self.letter = letter
        self.accidental = accidental
    }
}

extension NoteName {
    public var pitchClass: Int { value.class.semitones }

    public func isEnharmonic(with other: NoteName) -> Bool {
        pitchClass == other.pitchClass
    }

    public var simplestEnharmonic: NoteName { NoteName.chromaticWithFlats[pitchClass] }

    public var enharmonicEquivalents: [NoteName] {
        var equivalents: [NoteName] = []
        for letter in LetterName.allCases {
            for semitones in -2...2 {
                let candidate = NoteName(letter: letter, accidental: Accidental(semitones: semitones))
                if isEnharmonic(with: candidate) {
                    equivalents.append(candidate)
                }
            }
        }
        return equivalents
    }

    public static let chromaticWithSharps: [NoteName] = [.c, .cs, .d, .ds, .e, .f, .fs, .g, .gs, .a, .as_, .b]
    public static let chromaticWithFlats: [NoteName] = [.c, .db, .d, .eb, .e, .f, .gb, .g, .ab, .a, .bb, .b]

    public static func chromatic(preferring spelling: SpellingPreference) -> [NoteName] {
        switch spelling {
        case .sharps: chromaticWithSharps
        case .flats, .natural: chromaticWithFlats
        }
    }

    public static let c = NoteName(letter: .c, accidental: .natural)
    public static let cs = NoteName(letter: .c, accidental: .sharp)
    public static let db = NoteName(letter: .d, accidental: .flat)
    public static let d = NoteName(letter: .d, accidental: .natural)
    public static let ds = NoteName(letter: .d, accidental: .sharp)
    public static let eb = NoteName(letter: .e, accidental: .flat)
    public static let e = NoteName(letter: .e, accidental: .natural)
    public static let f = NoteName(letter: .f, accidental: .natural)
    public static let fs = NoteName(letter: .f, accidental: .sharp)
    public static let gb = NoteName(letter: .g, accidental: .flat)
    public static let g = NoteName(letter: .g, accidental: .natural)
    public static let gs = NoteName(letter: .g, accidental: .sharp)
    public static let ab = NoteName(letter: .a, accidental: .flat)
    public static let a = NoteName(letter: .a, accidental: .natural)
    public static let as_ = NoteName(letter: .a, accidental: .sharp)
    public static let bb = NoteName(letter: .b, accidental: .flat)
    public static let b = NoteName(letter: .b, accidental: .natural)

    public static func < (lhs: NoteName, rhs: NoteName) -> Bool {
        (lhs.pitchClass, lhs.letter) < (rhs.pitchClass, rhs.letter)
    }

    public typealias StringLiteralType = String

    public init(stringLiteral value: String) {
        let parsed: NoteName? = value.firstMatch(of: "([A-Ga-g])([#♯♭b]*)") { group in
            guard let letter = group(1), let accidental = group(2) else { return nil }
            return NoteName(
                letter: LetterName(stringLiteral: String(letter)),
                accidental: Accidental(stringLiteral: String(accidental))
            )
        }
        self = parsed ?? NoteName(letter: .c)
    }

    public var description: String { "\(letter)\(accidental)" }
}

extension NoteName {
    var value: Pitch::Pitch.Name { Pitch::Pitch.Name(letter.value, alteration: Integer(accidental.semitones)) }

    func transposed(by interval: Interval) -> NoteName {
        let letter = letter.advanced(by: interval.degree - 1)
        var alteration = (pitchClass + interval.semitones) % 12 - letter.semitonesFromC
        if alteration > 6 { alteration -= 12 }
        if alteration < -6 { alteration += 12 }
        return NoteName(letter: letter, accidental: Accidental(semitones: alteration))
    }
}

extension NoteName {

    private enum CodingKeys: String, CodingKey {
        case letter
        case type
        case accidental
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let accidental = try container.decode(Accidental.self, forKey: .accidental)
        if container.contains(.letter) {
            self.init(letter: try container.decode(LetterName.self, forKey: .letter), accidental: accidental)
            return
        }
        let type = try container.decode(Int.self, forKey: .type)
        guard let letter = LetterName.allCases.first(where: { $0.semitonesFromC == type }) else {
            throw DecodingError.dataCorruptedError(
                forKey: .type,
                in: container,
                debugDescription: "\(type) is not the semitones from C of a letter."
            )
        }
        self.init(letter: letter, accidental: accidental)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(letter, forKey: .letter)
        try container.encode(letter.semitonesFromC, forKey: .type)
        try container.encode(accidental, forKey: .accidental)
    }
}
