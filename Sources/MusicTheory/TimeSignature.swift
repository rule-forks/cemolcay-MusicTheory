//
//  TimeSignature.swift
//  MusicTheory iOS
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public struct TimeSignature: Codable, Hashable, CustomStringConvertible, Sendable {
    public var beats: Int

    public var beatUnit: Int

    public init(beats: Int = 4, beatUnit: Int = 4) {
        self.beats = beats
        self.beatUnit = beatUnit
    }
}

extension TimeSignature {
    public init(beats: Int, noteValue: NoteValueType) {
        self.beats = beats
        self.beatUnit = Int((1.0 / noteValue.rate).rounded())
    }

    public var noteValue: NoteValueType {
        let rate = 1.0 / Double(beatUnit)
        return NoteValueType.all.first { $0.rate == rate }
            ?? NoteValueType(rate: rate, description: "1/\(beatUnit)")
    }

    public var isCompound: Bool {
        return beats > 3 && beats % 3 == 0
    }

    public var description: String {
        return "\(beats)/\(beatUnit)"
    }
}
