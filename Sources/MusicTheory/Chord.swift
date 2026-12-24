//
//  Chord.swift
//  MusicTheory
//
//  Created by Cem Olcay on 22.10.2017.
//  Copyright © 2017 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public struct Chord: Hashable, Codable, CustomStringConvertible, Sendable {
    public let type: ChordType

    public let root: NoteName

    public var bass: NoteName?

    public var inversion: Int

    public init(type: ChordType, root: NoteName, bass: NoteName? = nil, inversion: Int = 0) {
        self.type = type
        self.root = root
        self.bass = bass
        self.inversion = inversion
    }
}

extension Chord {
    public var noteNames: [NoteName] { type.intervals.map(root.transposed(by:)) }

    public var inversions: [Chord] {
        return (0..<noteNames.count).map {
            Chord(type: type, root: root, bass: bass, inversion: $0)
        }
    }

    public func pitches(octave: Int) -> [Pitch] {
        let intervals = type.intervals
        let root = Pitch(noteName: root, octave: octave)
        let rotation = inversion % intervals.count
        let rotated = intervals[rotation...] + intervals[..<rotation]
        return zip(0..., rotated).map { index, interval in
            var pitch = root + interval
            pitch.octave += index < intervals.count - inversion ? 0 : 1
            return pitch
        }
    }

    public func pitches(octaves: [Int]) -> [Pitch] {
        return octaves.flatMap { pitches(octave: $0) }.sorted()
    }

    public var notation: String {
        let sym = type.symbol == "M" ? "" : type.symbol
        var n = "\(root)\(sym)"
        if let bass {
            n += "/\(bass)"
        } else if inversion > 0, inversion < noteNames.count {
            n += "/\(noteNames[inversion])"
        }
        return n
    }

    public var description: String {
        let inv = inversion > 0 ? " (\(inversion). inversion)" : ""
        return "\(root) \(type.fullName)\(inv)"
    }
}
