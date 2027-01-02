//
//  Interval.swift
//  MusicTheory
//
//  Created by Cem Olcay on 22.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Pitch

extension Interval {
    public enum Quality: Int, Codable, Hashable, CaseIterable, CustomStringConvertible, Sendable {
        case doublyDiminished = -3
        case diminished = -2
        case minor = -1
        case perfect = 0
        case major = 1
        case augmented = 2
        case doublyAugmented = 3
    }
}

extension Interval.Quality {
    public var notation: String {
        switch self {
        case .doublyDiminished: "dd"
        case .diminished: "d"
        case .minor: "m"
        case .perfect: "P"
        case .major: "M"
        case .augmented: "A"
        case .doublyAugmented: "AA"
        }
    }

    public var description: String {
        switch self {
        case .doublyDiminished: "Doubly Diminished"
        case .diminished: "Diminished"
        case .minor: "Minor"
        case .perfect: "Perfect"
        case .major: "Major"
        case .augmented: "Augmented"
        case .doublyAugmented: "Doubly Augmented"
        }
    }
}

extension Interval.Quality {
    init?(_ value: Pitch::Pitch.Interval.Quality) {
        switch value {
        case .diminished(.twice): self = .doublyDiminished
        case .diminished(.once): self = .diminished
        case .minor: self = .minor
        case .perfect: self = .perfect
        case .major: self = .major
        case .augmented(.once): self = .augmented
        case .augmented(.twice): self = .doublyAugmented
        case .diminished, .augmented: return nil
        }
    }

    var value: Pitch::Pitch.Interval.Quality {
        switch self {
        case .doublyDiminished: .diminished(.twice)
        case .diminished: .diminished(.once)
        case .minor: .minor
        case .perfect: .perfect
        case .major: .major
        case .augmented: .augmented(.once)
        case .doublyAugmented: .augmented(.twice)
        }
    }
}
