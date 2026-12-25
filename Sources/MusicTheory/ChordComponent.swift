//
//  ChordComponent.swift
//  MusicTheory
//
//  Created by Cem Olcay on 2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public enum ChordComponent: Int, Hashable, Comparable, Codable,
    CaseIterable, CustomStringConvertible, Sendable
{
    case minorSecond = 1
    case majorSecond = 2
    case minorThird = 3
    case majorThird = 4
    case perfectFourth = 5
    case diminishedFifth = 6
    case perfectFifth = 7
    case augmentedFifth = 8
    case majorSixth = 9
    case diminishedSeventh = 10
    case minorSeventh = 11
    case majorSeventh = 12
    case flatNinth = 13
    case ninth = 14
    case sharpNinth = 15
    case flatEleventh = 16
    case eleventh = 17
    case sharpEleventh = 18
    case flatThirteenth = 19
    case thirteenth = 20
    case sharpThirteenth = 21
}

extension ChordComponent {
    public var interval: Interval {
        switch self {
        case .minorSecond: .m2
        case .majorSecond: .M2
        case .minorThird: .m3
        case .majorThird: .M3
        case .perfectFourth: .P4
        case .diminishedFifth: .d5
        case .perfectFifth: .P5
        case .augmentedFifth: .A5
        case .majorSixth: .M6
        case .diminishedSeventh: .d7
        case .minorSeventh: .m7
        case .majorSeventh: .M7
        case .flatNinth: .m9
        case .ninth: .M9
        case .sharpNinth: .A9
        case .flatEleventh: .d11
        case .eleventh: .P11
        case .sharpEleventh: .A11
        case .flatThirteenth: .m13
        case .thirteenth: .M13
        case .sharpThirteenth: .A13
        }
    }

    public init?(interval: Interval) {
        switch (interval.degree, interval.quality) {
        case (2, .minor): self = .minorSecond
        case (2, .major): self = .majorSecond
        case (3, .minor): self = .minorThird
        case (3, .major): self = .majorThird
        case (4, .perfect): self = .perfectFourth
        case (5, .diminished): self = .diminishedFifth
        case (5, .perfect): self = .perfectFifth
        case (5, .augmented): self = .augmentedFifth
        case (6, .major): self = .majorSixth
        case (7, .diminished): self = .diminishedSeventh
        case (7, .minor): self = .minorSeventh
        case (7, .major): self = .majorSeventh
        case (9, .minor): self = .flatNinth
        case (9, .major): self = .ninth
        case (9, .augmented): self = .sharpNinth
        case (11, .diminished): self = .flatEleventh
        case (11, .perfect): self = .eleventh
        case (11, .augmented): self = .sharpEleventh
        case (13, .minor): self = .flatThirteenth
        case (13, .major): self = .thirteenth
        case (13, .augmented): self = .sharpThirteenth
        default: return nil
        }
    }

    public static func < (lhs: ChordComponent, rhs: ChordComponent) -> Bool {
        return lhs.rawValue < rhs.rawValue
    }

    public var symbol: String {
        switch self {
        case .minorSecond: "b2"
        case .majorSecond: "2"
        case .minorThird: "b3"
        case .majorThird: "3"
        case .perfectFourth: "4"
        case .diminishedFifth: "b5"
        case .perfectFifth: "5"
        case .augmentedFifth: "#5"
        case .majorSixth: "6"
        case .diminishedSeventh: "bb7"
        case .minorSeventh: "b7"
        case .majorSeventh: "7"
        case .flatNinth: "b9"
        case .ninth: "9"
        case .sharpNinth: "#9"
        case .flatEleventh: "b11"
        case .eleventh: "11"
        case .sharpEleventh: "#11"
        case .flatThirteenth: "b13"
        case .thirteenth: "13"
        case .sharpThirteenth: "#13"
        }
    }

    public var description: String { symbol }
}
