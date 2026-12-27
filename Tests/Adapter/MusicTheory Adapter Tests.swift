import Foundation
import MusicTheory
import Testing

@Suite struct `MusicTheory Adapter Tests` {
    @Test func `a tone halfway between two notes goes to the note the original gives`() {
        #expect(Pitch.nearest(frequency: 440 * pow(2, 0.5 / 12)) == "A#4")
        #expect(Pitch.nearest(frequency: 440 * pow(2, -99.5 / 12)) == Pitch(midiNote: -31))
        #expect(Pitch.nearest(frequency: 466.2, spelling: .flats) == "Bb4")
        #expect(Pitch.nearest(frequency: 432, a4: 432) == "A4")
    }

    @Test func `a number below zero keeps the octave the original gives it`() {
        #expect(Pitch(midiNote: -1).description == "B-1")
        #expect(Pitch(midiNote: -12).description == "C-2")
        #expect(Pitch(midiNote: -13).midiNoteNumber == -1)
    }

    @Test func `a unison stays a unison when it is inverted, and an octave becomes one`() {
        #expect(Interval.P1.inverted == .P1)
        #expect(Interval.P8.inverted == .P1)
        #expect(Interval.A1.inverted == .d1)
        #expect(Interval.d8.inverted == .A1)
        #expect(Interval.M9.inverted == .m7)
        #expect(Interval.M9.simple == .M2)
        #expect(Interval.P8.simple == .P8)
    }

    @Test func `quality and degree stay with the interval, also when it was made from semitones`() {
        for interval in Interval.all {
            let made = Interval(semitones: interval.semitones, degree: interval.degree)
            #expect(made == interval)
            #expect(made?.quality == interval.quality)
            #expect(Interval(quality: interval.quality, degree: interval.degree) == interval)
        }
        #expect(Interval(semitones: 9, degree: 3) == nil)
        #expect(Interval(quality: .perfect, degree: 0) == nil)
    }

    @Test func `the interval between two pitches is measured upward, and a crossing one has the degree 1`() {
        let low = Pitch(noteName: "Cb", octave: 4)
        let high = Pitch(noteName: "B#", octave: 3)
        #expect(low.interval(to: high) == .A1)
        #expect(high.interval(to: low) == .A1)
        #expect(("C4" as Pitch) - "G4" == .P5)
        #expect(("C4" as Pitch).interval(to: "F###4") == .P1)
    }

    @Test func `a pitch goes down by an interval with the right letter, over more than an octave`() {
        #expect(("C4" as Pitch) - .m2 == "B3")
        #expect(("Eb4" as Pitch) - .M10 == "Cb3")
        #expect(("F#4" as Pitch) + .A15 == "F##6")
    }

    @Test func `an alteration past six semitones is folded back`() {
        let root = NoteName(letter: .f, accidental: 6)
        #expect(Scale(type: .lydian, root: root).noteNames.map(\.accidental.semitones) == [6, -6, -6, -6, 6, 6, 6])
        #expect(Scale(type: .major, root: NoteName(letter: .b, accidental: 6)).noteNames[1].accidental.semitones == -5)
    }

    @Test func `text without a note is C, and a note is found inside a text`() {
        #expect(NoteName(stringLiteral: "") == .c)
        #expect(NoteName(stringLiteral: "xx Eb") == .eb)
        #expect(Pitch(stringLiteral: "H").description == "C0")
        #expect(Pitch(stringLiteral: "C#x5 D6").description == "D6")
        #expect(Pitch(stringLiteral: "f99999999999999999999").description == "F0")
        #expect(NoteName(stringLiteral: "g♯♯b") == .gs)
    }

    @Test func `a chord inverted past its last note goes up as a whole`() {
        let chord = Chord(type: .major, root: .c, inversion: 4)
        #expect(chord.pitches(octave: 3) == ["E4", "G4", "C4"])
        #expect(chord.notation == "C")
        #expect(Chord(type: .minor7, root: "C#", inversion: 3).notation == "C♯m7/B")
    }

    @Test func `a chord is named from every part of it`() {
        #expect(ChordType(components: [.minorThird, .diminishedFifth, .minorSeventh, .flatNinth])?.symbol == "ø7(b9)")
        #expect(ChordType(components: [.majorThird, .diminishedSeventh, .sharpNinth])?.symbol == "dim7")
        #expect(ChordType(components: [.minorThird, .majorSeventh, .ninth])?.fullName == "Minor Major 9th")
        #expect(ChordType(components: [.perfectFourth, .minorSeventh])?.fullName == "Suspended 4th 7th")
        #expect(ChordType(components: [.majorThird, .ninth, .sharpEleventh])?.fullName == "Major Add 9 (#11)")
        #expect(ChordType(components: [.perfectFifth]) == nil)
    }

    @Test func `a chord cannot have two thirds or a part without a name`() {
        guard case .failure(.conflictingComponents(.minorThird, .majorThird)) = ChordType.from(intervals: [.m3, .M3]) else {
            Issue.record("two thirds were taken")
            return
        }
        guard case .failure(.unrecognizedInterval(.A2)) = ChordType.from(intervals: [.M3, .A2]) else {
            Issue.record("an augmented second was taken")
            return
        }
    }

    @Test func `a pitch is stored as its number and a chord with its parts`() throws {
        let pitch = try JSONDecoder().decode([Pitch].self, from: Data("[61]".utf8))
        #expect(pitch == ["C#4"])
        #expect(try JSONEncoder().encode(["Db4" as Pitch]) == Data("[61]".utf8))
        let chord = Chord(type: .dominant9, root: .bb, bass: .d, inversion: 1)
        #expect(try JSONDecoder().decode(Chord.self, from: JSONEncoder().encode(chord)) == chord)
    }

    @Test func `the multipliers are the nearest numbers to the exact fractions`() {
        #expect(NoteModifier.allCases.map(\.multiplier) == [1, 1.5, 1.75, 2.0 / 3.0, 4.0 / 5.0, 4.0 / 7.0])
    }

    @Test func `a note number past the range of Int stops the program, as the original does`() async {
        #expect(Pitch(noteName: .init(letter: .c), octave: Int.max / 12 - 1).midiNoteNumber == Int.max / 12 * 12)
        await #expect(processExitsWith: .failure) {
            _ = Pitch(noteName: .init(letter: .c), octave: Int.max / 12).midiNoteNumber
        }
    }
}
