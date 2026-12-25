import MusicTheory

Same(
    make: Input.init,
    show: \.text,
    causes: Input.causes,
    operations: [
        ("note names", { Reading.names($0) }),
        ("intervals", { Reading.interval($0) }),
        ("transposing", { Reading.transposing($0) }),
        ("intervals between pitches", { Reading.between($0) }),
        ("numbers and frequencies", { Reading.frequencies($0) }),
        ("chords", { Reading.chords($0) }),
        ("recognising chords", { Reading.recognising($0) }),
        ("scales", { Reading.scales($0) }),
        ("texts", { Reading.texts($0) }),
        ("note values and durations", { Reading.durations($0) }),
        ("stored forms", { try Stored.written($0) }),
        ("reading stored forms", { Stored.read($0) }),
    ]
).run()
