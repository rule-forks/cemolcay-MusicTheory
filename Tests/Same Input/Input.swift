import MusicTheory

struct Input {
    var letter: LetterName
    var alteration: Int
    var octave: Int
    var otherLetter: LetterName
    var otherAlteration: Int
    var otherOctave: Int
    var quality: Interval.Quality
    var degree: Int
    var semitones: Int
    var intervals: [(quality: Interval.Quality, degree: Int)]
    var chordType: Int
    var components: [ChordComponent]
    var inversion: Int
    var octaves: [Int]
    var scale: Int
    var midi: Int
    var frequency: Double
    var a4: Double
    var bpm: Double
    var beats: Int
    var beatUnit: Int
    var noteType: Int
    var modifier: NoteModifier
    var sampleRate: Double
    var texts: [String]
    var forms: [String]

    var root: NoteName { NoteName(letter: letter, accidental: Accidental(semitones: alteration)) }
    var otherRoot: NoteName { NoteName(letter: otherLetter, accidental: Accidental(semitones: otherAlteration)) }
    var pitch: Pitch { Pitch(noteName: root, octave: octave) }
    var otherPitch: Pitch { Pitch(noteName: otherRoot, octave: otherOctave) }

    var text: String {
        """
        pitch \(letter) \(alteration) \(octave), other \(otherLetter) \(otherAlteration) \(otherOctave)
        interval \(quality.notation)\(degree), semitones \(semitones), list \(intervals.map { "\($0.quality.notation)\($0.degree)" })
        chord type \(chordType), components \(components.map(\.rawValue)), inversion \(inversion), octaves \(octaves), scale \(scale)
        midi \(midi), frequency \(frequency), a4 \(a4)
        bpm \(bpm), \(beats)/\(beatUnit), note type \(noteType), modifier \(modifier), sample rate \(sampleRate)
        texts \(texts.map(\.debugDescription))
        forms \(forms)
        """
    }

    init(_ random: inout Random) {
        letter = random.pick(LetterName.allCases)
        alteration = Self.alteration(&random)
        octave = Self.octave(&random)
        otherLetter = random.pick(LetterName.allCases)
        otherAlteration = Self.alteration(&random)
        otherOctave = Self.octave(&random)
        quality = random.pick(Interval.Quality.allCases)
        degree = Self.degree(&random)
        semitones = random.chance(90) ? random.number(-4...30) : random.pick([-1000, -13, 36, 48, 1000])
        intervals = []
        for _ in 0..<random.number(0...6) {
            intervals.append(
                random.chance(70)
                    ? Self.named(&random)
                    : (random.pick(Interval.Quality.allCases), random.number(1...15))
            )
        }
        chordType = random.number(0...(Reading.chordTypes.count - 1))
        components = ChordComponent.allCases.filter { _ in random.chance(18) }
        inversion = random.chance(85) ? random.number(0...3) : random.number(4...9)
        octaves = []
        for _ in 0..<random.number(0...3) { octaves.append(random.number(-1...9)) }
        scale = random.number(0...(ScaleType.allScales.count - 1))
        midi = random.chance(80) ? random.number(0...127) : random.number(-300...400)
        if random.chance(5) { midi = random.pick([-1_000_000, -13, -12, -1, 1_000_000]) }
        frequency = random.chance(90) ? Double(random.number(8_000...20_000_000)) / 1000.0 : random.pick([1e-6, 1.0, 8.1757989156, 20_000.0, 1e9])
        a4 = random.chance(60) ? 440.0 : random.pick([415.0, 432.0, 442.0, 466.16, 1.0, 1000.5])
        bpm = random.chance(70) ? Double(random.number(20...300)) : Double(random.number(1...4_000_000)) / 1000.0
        if random.chance(3) { bpm = random.pick([0.0, -120.0, 1e300, 1e-300]) }
        beats = random.chance(90) ? random.number(1...16) : random.pick([-6, 0, 17, 21, 96])
        beatUnit = random.chance(85) ? random.pick([1, 2, 4, 8, 16, 32, 64]) : random.pick([-4, 0, 3, 5, 12, 128, 1000])
        noteType = random.number(0...(NoteValueType.all.count - 1))
        modifier = random.pick(NoteModifier.allCases)
        sampleRate = random.pick([44100.0, 48000.0, 96000.0, 22050.0, 1.0, 0.0])
        texts = []
        for _ in 0..<4 { texts.append(Self.name(&random)) }
        forms = Stored.forms(&random)
    }

    static func alteration(_ random: inout Random) -> Int {
        random.chance(90) ? random.number(-2...2) : random.number(-14...14)
    }

    static func octave(_ random: inout Random) -> Int {
        random.chance(90) ? random.number(-1...9) : random.pick([-1_000, -12, -3, -2, 10, 11, 20, 1_000])
    }

    static func degree(_ random: inout Random) -> Int {
        if random.chance(85) { return random.number(1...15) }
        return random.pick([-7, -1, 0, 16, 17, 22, 23, 29, 50, 64, 701])
    }

    static func named(_ random: inout Random) -> (Interval.Quality, Int) {
        let interval = random.pick(Interval.all)
        return (interval.quality, interval.degree)
    }

    static let pieces = [
        "A", "B", "C", "D", "E", "F", "G", "a", "b", "c", "d", "e", "f", "g", "H", "x",
        "#", "♯", "♭", "b", "𝄫", "𝄪", "♮", "-", "+", "0", "1", "4", "9", "10", "007", " ", "", "/", "m", "é", "e\u{301}",
        "\r\n", "\u{1F600}", "99999999999999999999",
    ]

    static func name(_ random: inout Random) -> String {
        var text = ""
        if random.chance(65) {
            text = random.pick(["C", "D", "E", "F", "G", "A", "B", "c", "d", "e", "f", "g", "a", "b"])
            text += random.pick(["", "", "#", "b", "##", "bb", "♯", "♭", "###", "#b"])
            if random.chance(70) { text += "\(random.number(-2...10))" }
        } else {
            for _ in 0..<random.number(0...6) { text += random.pick(pieces) }
        }
        if random.chance(20) {
            var scalars = Array(text.unicodeScalars)
            scalars.insert(contentsOf: Array(random.pick(pieces).unicodeScalars), at: random.number(0...scalars.count))
            var changed = String.UnicodeScalarView()
            changed.append(contentsOf: scalars)
            text = String(changed)
        }
        return text
    }
}
