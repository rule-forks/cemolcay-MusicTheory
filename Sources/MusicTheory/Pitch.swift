//
//  Pitch.swift
//  MusicTheory
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Foundation
internal import Pitch

public func + (lhs: Pitch, rhs: Interval) -> Pitch {
    lhs.transposed(by: rhs)
}

public func - (lhs: Pitch, rhs: Interval) -> Pitch {
    Pitch(lhs.value.transposed(by: -rhs.value))
}

public func - (lhs: Pitch, rhs: Pitch) -> Interval {
    lhs.interval(to: rhs)
}

public func + (pitch: Pitch, halfstep: Int) -> Pitch {
    Pitch(midiNote: pitch.midiNoteNumber + halfstep)
}

public func - (pitch: Pitch, halfstep: Int) -> Pitch {
    Pitch(midiNote: pitch.midiNoteNumber - halfstep)
}

public struct Pitch: RawRepresentable, Codable, Hashable, Comparable,
    ExpressibleByIntegerLiteral, ExpressibleByStringLiteral, CustomStringConvertible, Sendable
{
    public var noteName: NoteName

    public var octave: Int

    public init(noteName: NoteName, octave: Int) {
        self.noteName = noteName
        self.octave = octave
    }
}

extension Pitch {
    public init(midiNote: Int, spelling: SpellingPreference = .sharps) {
        noteName = NoteName.chromatic(preferring: spelling)[Pitch::Pitch.Class(Integer(midiNote)).semitones]
        octave = midiNote / 12 - 1
    }

    public typealias RawValue = Int

    public var rawValue: Int { midiNoteNumber }

    public init?(rawValue: Int) {
        self.init(midiNote: rawValue)
    }

    @inline(__always)
    public var midiNoteNumber: Int { Int(value.pitch.semitones + 12) }

    public func frequency(a4: Double = 440.0) -> Double {
        a4 * pow(2.0, Double(midiNoteNumber - 69) / 12.0)
    }

    public func isEnharmonic(with other: Pitch) -> Bool {
        midiNoteNumber == other.midiNoteNumber
    }

    public func transposed(by interval: Interval) -> Pitch {
        Pitch(value.transposed(by: interval.value))
    }

    public func interval(to other: Pitch) -> Interval {
        let (bottom, top) = self < other ? (self, other) : (other, self)
        let interval = bottom.value.interval(to: top.value)
        let measured = interval.number > 0 ? Interval(interval) : Interval(semitones: Int(interval.semitones), degree: 1)
        return measured ?? .P1
    }

    public static func nearest(
        frequency: Double,
        a4: Double = 440.0,
        spelling: SpellingPreference = .sharps
    ) -> Pitch {
        Pitch(midiNote: Int((12.0 * log2(frequency / a4) + 69.0).rounded()), spelling: spelling)
    }

    public typealias IntegerLiteralType = Int

    public init(integerLiteral value: Int) {
        self = Pitch(midiNote: value)
    }

    public typealias StringLiteralType = String

    public init(stringLiteral value: String) {
        let parsed: Pitch? = value.firstMatch(of: "([A-Ga-g])([#♯♭b]*)(-?)(\\d+)") { group in
            guard let letter = group(1), let accidental = group(2), let sign = group(3), let number = group(4) else {
                return nil
            }
            return Pitch(
                noteName: NoteName(
                    letter: LetterName(stringLiteral: String(letter)),
                    accidental: Accidental(stringLiteral: String(accidental))
                ),
                octave: (Int(number) ?? 0) * (sign == "-" ? -1 : 1)
            )
        }
        self = parsed ?? Pitch(noteName: NoteName(letter: .c), octave: 0)
    }

    public static func == (lhs: Pitch, rhs: Pitch) -> Bool {
        lhs.noteName == rhs.noteName && lhs.octave == rhs.octave
    }

    @inline(__always)
    public static func < (lhs: Pitch, rhs: Pitch) -> Bool {
        lhs.midiNoteNumber < rhs.midiNoteNumber
    }

    public var description: String { "\(noteName)\(octave)" }
}

extension Pitch {
    init(_ value: Pitch::Pitch.Written) {
        self.init(
            noteName: NoteName(letter: LetterName(value.name.letter), accidental: Accidental(semitones: Int(value.name.alteration))),
            octave: Int(value.octave)
        )
    }

    @inline(__always)
    var value: Pitch::Pitch.Written { Pitch::Pitch.Written(noteName.value, octave: Integer(octave)) }
}
