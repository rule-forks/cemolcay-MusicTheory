//
//  ChordType.swift
//  MusicTheory
//
//  Created by Cem Olcay on 2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public enum ChordRecognitionError: Swift.Error, CustomStringConvertible, Sendable {
    case noThirdOrSuspension
    case conflictingComponents(ChordComponent, ChordComponent)
    case unrecognizedInterval(Interval)
}

extension ChordRecognitionError {
    public var description: String {
        switch self {
        case .noThirdOrSuspension:
            return "No third or suspension found"

        case .conflictingComponents(let a, let b):
            return "Conflicting components: \(a) and \(b)"

        case .unrecognizedInterval(let i):
            return "Unrecognized interval: \(i.notation)"
        }
    }
}
