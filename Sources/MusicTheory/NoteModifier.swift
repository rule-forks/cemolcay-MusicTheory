//
//  NoteValue.swift
//  MusicTheory iOS
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Tempo

public enum NoteModifier: Codable, CaseIterable, Hashable, CustomStringConvertible, Sendable {
    case `default`
    case dotted
    case doubleDotted
    case triplet
    case quintuplet
    case septuplet
}

extension NoteModifier {
    public var multiplier: Double {
        switch self {
        case .default: 1
        case .dotted: Self.dottedMultiplier
        case .doubleDotted: Self.doubleDottedMultiplier
        case .triplet: Self.tripletMultiplier
        case .quintuplet: Self.quintupletMultiplier
        case .septuplet: Self.septupletMultiplier
        }
    }

    public var description: String {
        switch self {
        case .default: ""
        case .dotted: "D"
        case .doubleDotted: "DD"
        case .triplet: "T"
        case .quintuplet: "Q"
        case .septuplet: "S"
        }
    }
}

extension NoteModifier {
    private static let dottedMultiplier = Tempo::Tempo.Note.whole.dotted().wholes.approximation
    private static let doubleDottedMultiplier = Tempo::Tempo.Note.whole.dotted(2).wholes.approximation
    private static let tripletMultiplier = tuplet(3, in: 2)
    private static let quintupletMultiplier = tuplet(5, in: 4)
    private static let septupletMultiplier = tuplet(7, in: 4)

    private static func tuplet(_ count: Cardinal, in space: Cardinal) -> Double {
        do throws(Tempo::Tempo.Note.Error) {
            return try Tempo::Tempo.Note.whole.tuplet(count, in: space).wholes.approximation
        } catch {
            preconditionFailure()
        }
    }
}
