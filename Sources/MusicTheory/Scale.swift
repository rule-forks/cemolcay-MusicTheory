//
//  Scale.swift
//  MusicTheory
//
//  Created by Cem Olcay on 24.10.2017.
//  Copyright © 2017 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public struct Scale: Hashable, Codable, CustomStringConvertible, Sendable {
    public var root: NoteName

    public var intervals: [Interval]

    public let description: String

    public init(type: ScaleType, key: NoteName) {
        self.root = key
        self.intervals = type.intervals
        self.description = type.description
    }
}

extension Scale {
    public init(type: ScaleType, root: NoteName) {
        self.root = root
        self.intervals = type.intervals
        self.description = type.description
    }

    public init(intervals: [Interval], root: NoteName, description: String) {
        self.root = root
        self.intervals = intervals
        self.description = description
    }

    public var noteNames: [NoteName] { intervals.map(root.transposed(by:)) }

    public func pitches(in octave: Int) -> [Pitch] {
        return pitches(octaves: [octave])
    }

    public func pitches(octaves: ClosedRange<Int>) -> [Pitch] {
        return pitches(octaves: Array(octaves))
    }

    public func pitches(octave: Int) -> [Pitch] {
        return pitches(octaves: [octave])
    }

    public func pitches(octaves: Int...) -> [Pitch] {
        return pitches(octaves: octaves)
    }

    public func pitches(octaves: [Int]) -> [Pitch] {
        var result = [Pitch]()
        for octave in octaves {
            let rootPitch = Pitch(noteName: root, octave: octave)
            result += intervals.map { rootPitch + $0 }
        }
        return result
    }

    public func degree(of noteName: NoteName) -> Int? {
        return noteNames.firstIndex(of: noteName).map { $0 + 1 }
    }

    public var type: ScaleType {
        return ScaleType(intervals: intervals, description: description)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(root)
        hasher.combine(intervals)
        hasher.combine(description)
    }

    public static func == (lhs: Scale, rhs: Scale) -> Bool {
        return lhs.root == rhs.root && lhs.intervals == rhs.intervals && lhs.description == rhs.description
    }
}
