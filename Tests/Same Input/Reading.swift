import MusicTheory

enum Reading {
    static var chordTypes: [ChordType] {
        [
            .major, .minor, .diminished, .augmented, .sus2, .sus4, .major6, .minor6,
            .dominant7, .major7, .minor7, .minorMajor7, .diminished7, .halfDiminished7, .augmented7, .augmentedMajor7,
            .dominant9, .major9, .minor9, .dominant11, .dominant13, .major13, .minor11, .minor13,
        ]
    }

    static func interval(_ value: Interval) -> String {
        "\(value.notation) \(value.semitones) \(value.quality.rawValue) \(value.degree)"
    }

    static func pitch(_ value: Pitch) -> String {
        "\(value.noteName.letter.rawValue) \(value.noteName.accidental.semitones) \(value.octave) \(value) \(value.midiNoteNumber)"
    }

    static func names(_ input: Input) -> String {
        let (name, other) = (input.root, input.otherRoot)
        var lines = [
            "\(name) \(name.pitchClass) \(name.simplestEnharmonic) \(name.enharmonicEquivalents.map(\.description))",
            "\(name.isEnharmonic(with: other)) \(name == other) \(name < other) \(other < name)",
            "\(input.letter) \(input.letter.semitonesFromC) \(input.letter.diatonicDistance(to: input.otherLetter)) \(input.letter < input.otherLetter)",
            "\(input.letter.advanced(by: input.semitones)) \(input.letter.advanced(by: -input.degree))",
        ]
        let (accidental, second) = (name.accidental, other.accidental)
        lines.append(
            "\(accidental.notation) \(accidental.rawValue) \((accidental + second).semitones) \((accidental - second).semitones) \((accidental + input.semitones).semitones) \((accidental - input.semitones).semitones) \(accidental < second)"
        )
        for spelling in [SpellingPreference.sharps, .flats, .natural] {
            lines.append("\(NoteName.chromatic(preferring: spelling).map(\.description))")
        }
        return lines.joined(separator: "\n")
    }

    static func interval(_ input: Input) -> String {
        var lines: [String] = []
        if let value = Interval(quality: input.quality, degree: input.degree) {
            lines.append("\(interval(value)) \(value) \(value.isCompound) \(value.quality) \(value.quality.notation)")
            lines.append("simple \(interval(value.simple)), inverted \(interval(value.inverted))")
        } else {
            lines.append("no interval of this quality and degree")
        }
        let measured = Interval(semitones: input.semitones, degree: input.degree)
        lines.append("of semitones \(measured.map(interval) ?? "none")")
        let list = input.intervals.compactMap { Interval(quality: $0.quality, degree: $0.degree) }
        lines.append("sorted \(list.sorted().map(\.notation))")
        if let first = list.first {
            lines.append("\(list.map { first.isEnharmonic(with: $0) }) \(list.map { first == $0 })")
        }
        return lines.joined(separator: "\n")
    }

    static func transposing(_ input: Input) -> String {
        let pitch = input.pitch
        var lines: [String] = []
        var steps = Interval.all
        if let value = Interval(quality: input.quality, degree: input.degree) { steps.append(value) }
        for step in steps {
            let up = pitch + step
            let down = pitch - step
            lines.append("\(step.notation): \(Self.pitch(up)) | \(Self.pitch(down)) | \((up - pitch).notation) \((pitch - down).notation)")
        }
        lines.append("\(Self.pitch(pitch.transposed(by: .P8)))")
        lines.append("\(Self.pitch(pitch + input.semitones)) | \(Self.pitch(pitch - input.semitones))")
        return lines.joined(separator: "\n")
    }

    static func between(_ input: Input) -> String {
        let (pitch, other) = (input.pitch, input.otherPitch)
        let natural = Pitch(noteName: NoteName(letter: input.otherLetter), octave: input.octave)
        return [
            interval(pitch - other), interval(other - pitch), interval(pitch.interval(to: natural)), interval(natural - pitch),
            "\(pitch == other) \(pitch < other) \(other < pitch) \(pitch.isEnharmonic(with: other))",
        ].joined(separator: "\n")
    }

    static func frequencies(_ input: Input) -> String {
        var lines: [String] = []
        for spelling in [SpellingPreference.sharps, .flats, .natural] {
            lines.append(pitch(Pitch(midiNote: input.midi, spelling: spelling)))
            lines.append(pitch(Pitch.nearest(frequency: input.frequency, a4: input.a4, spelling: spelling)))
        }
        lines.append("\(input.pitch.rawValue) \(input.pitch.frequency()) \(input.pitch.frequency(a4: input.a4))")
        lines.append(Pitch(rawValue: input.midi).map(pitch) ?? "none")
        let literal = Pitch(integerLiteral: input.midi)
        lines.append("\(pitch(literal)) \(literal.frequency(a4: input.a4))")
        return lines.joined(separator: "\n")
    }

    static func chord(_ type: ChordType) -> String {
        "\(type.symbol) | \(type.fullName) | \(type) | \(type.intervals.map(\.notation)) | \(type.isTriad) \(type.isSeventh) \(type.isExtended) \(type.isSuspended) \(type.isAddChord) | \(type.components.map(\.rawValue).sorted())"
    }

    static func chords(_ input: Input) -> String {
        var lines: [String] = []
        var types = [chordTypes[input.chordType]]
        if let type = ChordType(components: Set(input.components)) {
            types.append(type)
        } else {
            lines.append("no chord of these components")
        }
        for type in types {
            lines.append(chord(type))
            var chord = Chord(type: type, root: input.root, inversion: input.inversion)
            let count = chord.noteNames.count
            lines.append("\(chord.noteNames.map(\.description)) \(chord.notation) \(chord)")
            for inverted in chord.inversions {
                lines.append("\(inverted.notation) \(inverted) \(inverted.pitches(octave: input.octave).map(pitch))")
            }
            if input.inversion <= count {
                lines.append("\(chord.pitches(octave: input.octave).map(pitch))")
                lines.append("\(chord.pitches(octaves: input.octaves).map(pitch))")
            }
            chord.bass = input.otherRoot
            lines.append("\(chord.notation) \(chord) \(chord == Chord(type: type, root: input.root, inversion: input.inversion))")
        }
        return lines.joined(separator: "\n")
    }

    static func recognising(_ input: Input) -> String {
        let list = input.intervals.compactMap { Interval(quality: $0.quality, degree: $0.degree) }
        var lines = ["\(list.map { ChordComponent(interval: $0).map(\.rawValue) ?? 0 })"]
        switch ChordType.from(intervals: list) {
        case .success(let type): lines.append(chord(type))
        case .failure(let error): lines.append("\(error)")
        }
        switch ChordType.from(intervals: chordTypes[input.chordType].intervals) {
        case .success(let type): lines.append("\(type == chordTypes[input.chordType]) \(type.symbol)")
        case .failure(let error): lines.append("\(error)")
        }
        for component in input.components {
            lines.append("\(component.interval.notation) \(component.symbol) \(component)")
        }
        return lines.joined(separator: "\n")
    }

    static func scales(_ input: Input) -> String {
        let named = Scale(type: ScaleType.allScales[input.scale], root: input.root)
        let list = input.intervals.compactMap { Interval(quality: $0.quality, degree: $0.degree) }
        let custom = Scale(intervals: list, root: input.root, description: "own \(input.scale)")
        var lines: [String] = []
        for scale in [named, custom] {
            lines.append("\(scale) \(scale.root) \(scale.intervals.map(\.notation))")
            lines.append("\(scale.noteNames.map(\.description))")
            lines.append("\(scale.pitches(octave: input.octave).map(pitch))")
            lines.append("\(scale.pitches(in: input.octave).map(\.description)) \(scale.pitches(octaves: input.octaves).map(\.description))")
            lines.append("\(scale.pitches(octaves: 3...4).map(\.description)) \(scale.pitches(octaves: 2, 5).map(\.description))")
            lines.append("\(scale.degree(of: input.otherRoot) ?? 0) \(scale.type) \(scale == named) \(scale.type == named.type)")
        }
        lines.append("\(Scale(type: ScaleType.allScales[input.scale], key: input.otherRoot).noteNames.map(\.description))")
        return lines.joined(separator: "\n")
    }

    static func texts(_ input: Input) -> String {
        input.texts.map { text in
            let letter = LetterName(stringLiteral: text)
            let name = NoteName(stringLiteral: text)
            let value = Pitch(stringLiteral: text)
            let accidental = Accidental(stringLiteral: text)
            return "\(letter.rawValue) | \(name.letter.rawValue) \(name.accidental.semitones) | \(pitch(value)) | \(accidental.semitones)"
        }
        .joined(separator: "\n")
    }

    static func durations(_ input: Input) -> String {
        let type = NoteValueType.all[input.noteType]
        let value = NoteValue(type: type, modifier: input.modifier)
        let tempo = Tempo(timeSignature: TimeSignature(beats: input.beats, beatUnit: input.beatUnit), bpm: input.bpm)
        let signature = tempo.timeSignature
        return [
            "\(value) \(value.rate) \(input.modifier) \(input.modifier.multiplier) \(value / .quarter) \(value / type)",
            "\(tempo) \(tempo.duration(of: value)) \(tempo.sampleLength(of: value)) \(tempo.sampleLength(of: value, sampleRate: input.sampleRate)) \(tempo.hertz(of: value))",
            "\(signature) \(signature.noteValue.rate) \(signature.noteValue) \(signature.isCompound) \(TimeSignature(beats: input.beats, noteValue: type))",
            "\(Tempo()) \(Tempo() == tempo)",
        ].joined(separator: "\n")
    }
}
