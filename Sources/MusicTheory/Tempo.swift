//
//  Tempo.swift
//  MusicTheory
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public import Foundation

public struct Tempo: Codable, Hashable, Equatable, CustomStringConvertible, Sendable {
    public var timeSignature: TimeSignature

    public var bpm: Double

    public init(timeSignature: TimeSignature = TimeSignature(), bpm: Double = 120.0) {
        self.timeSignature = timeSignature
        self.bpm = bpm
    }
}

extension Tempo {
    public func duration(of noteValue: NoteValue) -> TimeInterval {
        let secondsPerBeat = 60.0 / bpm
        let beatRate = 1.0 / Double(timeSignature.beatUnit)
        return secondsPerBeat * (noteValue.rate / beatRate)
    }

    public func sampleLength(of noteValue: NoteValue, sampleRate: Double = 44100.0) -> Double {
        return duration(of: noteValue) * sampleRate
    }

    public func hertz(of noteValue: NoteValue) -> Double {
        return 1.0 / duration(of: noteValue)
    }

    public static func == (lhs: Tempo, rhs: Tempo) -> Bool {
        return lhs.bpm == rhs.bpm && lhs.timeSignature == rhs.timeSignature
    }

    public var description: String {
        return "\(bpm) BPM (\(timeSignature))"
    }
}
