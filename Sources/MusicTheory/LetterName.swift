//
//  LetterName.swift
//  MusicTheory
//
//  Created by Cem Olcay on 2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Pitch

public enum LetterName: Int, CaseIterable, Comparable, Codable,
    ExpressibleByStringLiteral, CustomStringConvertible, Sendable
{
    case c = 0
    case d = 1
    case e = 2
    case f = 3
    case g = 4
    case a = 5
    case b = 6
}

extension LetterName {
    public var semitonesFromC: Int { value.class.semitones }

    public func advanced(by steps: Int) -> LetterName {
        LetterName(value.transposed(by: Integer(steps)))
    }

    public func diatonicDistance(to other: LetterName) -> Int {
        let below = Pitch::Pitch.Written(Pitch::Pitch.Name(value), octave: 0)
        let above = Pitch::Pitch.Written(Pitch::Pitch.Name(other.value), octave: other < self ? 1 : 0)
        return Int(below.interval(to: above).number) - 1
    }

    public static func < (lhs: LetterName, rhs: LetterName) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public typealias StringLiteralType = String

    public init(stringLiteral value: String) {
        switch value.lowercased() {
        case "a": self = .a
        case "b": self = .b
        case "d": self = .d
        case "e": self = .e
        case "f": self = .f
        case "g": self = .g
        default: self = .c
        }
    }

    public var description: String {
        switch self {
        case .c: "C"
        case .d: "D"
        case .e: "E"
        case .f: "F"
        case .g: "G"
        case .a: "A"
        case .b: "B"
        }
    }
}

extension LetterName {
    init(_ value: Pitch::Pitch.Letter) {
        switch value {
        case .c: self = .c
        case .d: self = .d
        case .e: self = .e
        case .f: self = .f
        case .g: self = .g
        case .a: self = .a
        case .b: self = .b
        }
    }

    var value: Pitch::Pitch.Letter {
        switch self {
        case .c: .c
        case .d: .d
        case .e: .e
        case .f: .f
        case .g: .g
        case .a: .a
        case .b: .b
        }
    }
}
