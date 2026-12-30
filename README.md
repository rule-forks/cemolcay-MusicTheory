# cemolcay-MusicTheory

A fork of [cemolcay/MusicTheory](https://github.com/cemolcay/MusicTheory) 2.0.2: its API over rule.codes' packages. Not affiliated with cemolcay.

The original is the work of cemolcay, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Cem Olcay's [MusicTheory](https://github.com/cemolcay/MusicTheory) 2.0.2, over rule.codes.

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `MusicTheory`, and the original's own tests pass against it.

| The original's name | What gives it here |
|---|---|
| `LetterName`, `NoteName`, `Pitch`: the class and number of a note, a note some letters up or down, transposing, the interval between two pitches | `Pitch.Letter`, `Pitch.Name` and `Pitch.Written` of rule.codes' [pitch](https://github.com/rule-codes/pitch) |
| `Interval`: its semitones, its inversion, which qualities a degree can have | `Pitch.Interval` of the same package, which the struct holds |
| `ScaleType`: the major scale and its modes, harmonic and melodic minor, the major and minor pentatonic | `Pitch.Scale.Kind` of the same package |
| `ChordType`: the triads, the sixth chords, the suspended chords and the common seventh chords | `Pitch.Chord.Kind` of the same package |
| `NoteModifier.multiplier` | the dots and tuplets of `Tempo.Note` in rule.codes' [tempo](https://github.com/rule-codes/tempo) |
| The other scales and chords, chord symbols and names, text and stored forms, `Accidental`, `TimeSignature`, `Tempo`, and the formulas between a pitch and a frequency | the original's code |

```swift
// The original
.package(url: "https://github.com/cemolcay/MusicTheory.git", from: "2.0.0")
.product(name: "MusicTheory", package: "MusicTheory")

// This fork
.package(url: "https://github.com/rule-forks/cemolcay-musictheory", branch: "main")
.product(name: "MusicTheory", package: "cemolcay-musictheory")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"MusicTheory"` alone, as the original's README shows, also changes to `.product(…)` as above: SwiftPM accepts the short name only where the package has the product's name.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/cemolcay/MusicTheory.git --mirror https://github.com/rule-forks/cemolcay-musictheory
```

This works for a dependency that writes `.product(name: "MusicTheory", package: "MusicTheory")`. It does not work for one that writes `"MusicTheory"` alone, because SwiftPM then finds no package of that name; that dependency must change its manifest first. Without a mirror SwiftPM refuses two packages with the same module.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27. There is no CocoaPods specification and no Xcode project: use the Swift package.

The API and what the tests expect are the original's. One file of the original's tests, `Tests/MusicTheoryTests/XCTestManifests.swift`, does not compile on Linux, in the original as here: it names a list `allTests` that does not exist. The copy in this repository gives an empty list there, which leaves every test and every expectation as it is: SwiftPM finds the tests itself.

No rule.codes package depends on this one.

`rule codes fork input` gives both packages the same input, made from a seed by `Tests/Same Input`: transposing, intervals between pitches, inversions, the notes of scales and chords, chord symbols and names, frequencies, durations and stored forms. It finds no difference there.

## Notice

The names, the tests and the code marked above as the original's are Cem Olcay's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the original keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
