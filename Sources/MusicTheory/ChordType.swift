//
//  ChordType.swift
//  MusicTheory
//
//  Created by Cem Olcay on 2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Pitch

public struct ChordType: Hashable, Codable, CustomStringConvertible, Sendable {
    public let components: Set<ChordComponent>

    public init?(components: Set<ChordComponent>) {
        guard !components.isDisjoint(with: [.minorThird, .majorThird, .majorSecond, .perfectFourth]) else { return nil }
        self.components = components
    }

    init(unchecked components: Set<ChordComponent>) {
        self.components = components
    }
}

extension ChordType {
    public static func from(intervals: [Interval]) -> Result<ChordType, ChordRecognitionError> {
        var placed = Set<ChordComponent>()
        for interval in intervals where interval != .P1 {
            guard let component = ChordComponent(interval: interval) else {
                return .failure(.unrecognizedInterval(interval))
            }
            for other in placed where other != component && other.interval.degree == interval.degree {
                return .failure(.conflictingComponents(other, component))
            }
            placed.insert(component)
        }
        guard let type = ChordType(components: placed) else {
            return .failure(.noThirdOrSuspension)
        }
        return .success(type)
    }

    public var intervals: [Interval] {
        let components = components.sorted()
        var intervals: [Interval] = []
        intervals.reserveCapacity(components.count + 1)
        intervals.append(.P1)
        for component in components { intervals.append(component.interval) }
        return intervals
    }

    public var isTriad: Bool { !hasSeventh && !isExtended }

    public var isSeventh: Bool { hasSeventh && !isExtended }

    public var isExtended: Bool { components.contains { $0 >= .flatNinth } }

    public var isSuspended: Bool {
        components.isDisjoint(with: [.minorThird, .majorThird])
            && !components.isDisjoint(with: [.majorSecond, .perfectFourth])
    }

    public var isAddChord: Bool { isExtended && !hasSeventh }

    public var symbol: String {
        if isDiminishedSeventh { return "dim7" }
        let prefix =
            if components.contains(.majorSecond) {
                "sus2"
            } else if components.contains(.perfectFourth) {
                "sus4"
            } else if components.isSuperset(of: [.minorThird, .diminishedFifth]) {
                components.contains(.minorSeventh) ? "ø" : "dim"
            } else if components.contains(.minorThird) {
                "m"
            } else if components.contains(.augmentedFifth) {
                "+"
            } else if components.contains(.diminishedFifth) {
                "b5"
            } else {
                ""
            }
        let suffix =
            if let highest = highestNaturalExtension {
                if components.contains(.majorSeventh) {
                    "Maj\(highest)"
                } else if components.contains(.minorSeventh) {
                    "\(highest)"
                } else {
                    "add\(highest)"
                }
            } else if components.contains(.majorSeventh) {
                "Maj7"
            } else if components.contains(.minorSeventh) {
                "7"
            } else if components.contains(.diminishedSeventh) {
                "dim7"
            } else if components.contains(.majorSixth) {
                "6"
            } else {
                ""
            }
        if suffix == "dim7" { return suffix }
        let altered = alteredExtensions
        let result = prefix + suffix + (altered.isEmpty ? "" : "(\(altered.map(\.symbol).joined()))")
        return result.isEmpty ? "M" : result
    }

    public var fullName: String {
        if isDiminishedSeventh { return "Diminished 7th" }
        if components.isSuperset(of: [.minorThird, .diminishedFifth, .minorSeventh]), !isExtended {
            return "Half-Diminished 7th"
        }
        let base =
            if components.contains(.majorSecond) {
                "Suspended 2nd"
            } else if components.contains(.perfectFourth) {
                "Suspended 4th"
            } else if components.isSuperset(of: [.minorThird, .diminishedFifth]) {
                components.contains(.minorSeventh) ? "Half-Diminished" : "Diminished"
            } else if components.contains(.minorThird) {
                "Minor"
            } else if components.contains(.augmentedFifth) {
                "Augmented"
            } else {
                "Major"
            }
        let highest = highestNaturalExtension
        let core =
            if components.contains(.majorSeventh) {
                if base == "Minor" {
                    "Minor Major \(highest ?? 7)th"
                } else if let highest {
                    "\(base) \(highest)th"
                } else {
                    "\(base) Major 7th"
                }
            } else if components.contains(.minorSeventh) {
                "\(base == "Major" ? "Dominant" : base) \(highest ?? 7)th"
            } else if let highest {
                "\(base) Add \(highest)"
            } else if components.contains(.majorSixth) {
                "\(base) 6th"
            } else {
                base
            }
        let altered = alteredExtensions
        return altered.isEmpty ? core : "\(core) (\(altered.map(\.description).joined(separator: ", ")))"
    }

    public var description: String { fullName }

    public static let major = ChordType(.major)
    public static let minor = ChordType(.minor)
    public static let diminished = ChordType(.diminished)
    public static let augmented = ChordType(.augmented)
    public static let sus2 = ChordType(.suspended(.second))
    public static let sus4 = ChordType(.suspended(.fourth))
    public static let major6 = ChordType(.sixth(.major))
    public static let minor6 = ChordType(.sixth(.minor))
    public static let dominant7 = ChordType(.seventh(.dominant))
    public static let major7 = ChordType(.seventh(.major))
    public static let minor7 = ChordType(.seventh(.minor))
    public static let minorMajor7 = ChordType(unchecked: [.minorThird, .perfectFifth, .majorSeventh])
    public static let diminished7 = ChordType(.seventh(.diminished))
    public static let halfDiminished7 = ChordType(.seventh(.halfDiminished))
    public static let augmented7 = ChordType(unchecked: [.majorThird, .augmentedFifth, .minorSeventh])
    public static let augmentedMajor7 = ChordType(unchecked: [.majorThird, .augmentedFifth, .majorSeventh])
    public static let dominant9 = ChordType(unchecked: [.majorThird, .perfectFifth, .minorSeventh, .ninth])
    public static let major9 = ChordType(unchecked: [.majorThird, .perfectFifth, .majorSeventh, .ninth])
    public static let minor9 = ChordType(unchecked: [.minorThird, .perfectFifth, .minorSeventh, .ninth])
    public static let dominant11 = ChordType(unchecked: [.majorThird, .perfectFifth, .minorSeventh, .ninth, .eleventh])
    public static let dominant13 = ChordType(unchecked: [.majorThird, .perfectFifth, .minorSeventh, .ninth, .eleventh, .thirteenth])
    public static let major13 = ChordType(unchecked: [.majorThird, .perfectFifth, .majorSeventh, .ninth, .eleventh, .thirteenth])
    public static let minor11 = ChordType(unchecked: [.minorThird, .perfectFifth, .minorSeventh, .ninth, .eleventh])
    public static let minor13 = ChordType(unchecked: [.minorThird, .perfectFifth, .minorSeventh, .ninth, .eleventh, .thirteenth])
}

extension ChordType {
    private init(_ kind: Pitch::Pitch.Chord.Kind) {
        self.init(unchecked: Set(kind.intervals.compactMap { ChordComponent(interval: Interval(unchecked: $0)) }))
    }
}

extension ChordType {
    private var hasSeventh: Bool {
        !components.isDisjoint(with: [.diminishedSeventh, .minorSeventh, .majorSeventh])
    }

    private var isDiminishedSeventh: Bool {
        components.isSuperset(of: [.minorThird, .diminishedFifth, .diminishedSeventh]) && !isExtended
    }

    private var highestNaturalExtension: Int? {
        if components.contains(.thirteenth) {
            13
        } else if components.contains(.eleventh) {
            11
        } else if components.contains(.ninth) {
            9
        } else {
            nil
        }
    }

    private var alteredExtensions: [ChordComponent] {
        components.filter { $0 >= .flatNinth && ![.ninth, .eleventh, .thirteenth].contains($0) }.sorted()
    }
}
