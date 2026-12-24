//
//  Accidental.swift
//  MusicTheory
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public func + (lhs: Accidental, rhs: Accidental) -> Accidental {
    return Accidental(semitones: lhs.semitones + rhs.semitones)
}

public func - (lhs: Accidental, rhs: Accidental) -> Accidental {
    return Accidental(semitones: lhs.semitones - rhs.semitones)
}

public func + (lhs: Accidental, rhs: Int) -> Accidental {
    return Accidental(semitones: lhs.semitones + rhs)
}

public func - (lhs: Accidental, rhs: Int) -> Accidental {
    return Accidental(semitones: lhs.semitones - rhs)
}

public struct Accidental: Codable, Hashable, Comparable, RawRepresentable,
    ExpressibleByIntegerLiteral, ExpressibleByStringLiteral, CustomStringConvertible, Sendable
{
    public let semitones: Int

    public init(semitones: Int) {
        self.semitones = semitones
    }
}

extension Accidental {
    public typealias RawValue = Int

    public var rawValue: Int { semitones }

    public init?(rawValue: Int) {
        self.semitones = rawValue
    }

    public static let doubleFlat = Accidental(semitones: -2)
    public static let flat = Accidental(semitones: -1)
    public static let natural = Accidental(semitones: 0)
    public static let sharp = Accidental(semitones: 1)
    public static let doubleSharp = Accidental(semitones: 2)

    public typealias IntegerLiteralType = Int

    public init(integerLiteral value: Int) {
        self.semitones = value
    }

    public typealias StringLiteralType = String

    public init(stringLiteral value: String) {
        var sum = 0
        for ch in value {
            switch ch {
            case "#", "♯": sum += 1
            case "b", "♭": sum -= 1
            default: break
            }
        }
        self.semitones = sum
    }

    public static func < (lhs: Accidental, rhs: Accidental) -> Bool {
        return lhs.semitones < rhs.semitones
    }

    public var description: String {
        switch semitones {
        case 0: return ""
        case -2: return "𝄫"
        case -1: return "♭"
        case 1: return "♯"
        case 2: return "𝄪"

        default:
            return String(repeating: semitones > 0 ? "♯" : "♭", count: abs(semitones))
        }
    }

    public var notation: String {
        return semitones == 0 ? "♮" : description
    }
}
