//
//  Interval.swift
//  MusicTheory
//
//  Created by Cem Olcay on 22.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Foundation
internal import Pitch

public struct Interval: Codable, Hashable, Comparable, CustomStringConvertible, Sendable {
    let value: Pitch::Pitch.Interval

    public let quality: Quality

    public let degree: Int
}

extension Interval {
    public var semitones: Int { Int(value.semitones) }

    public init?(quality: Quality, degree: Int) {
        guard degree >= 1 else { return nil }
        do throws(Pitch::Pitch.Interval.Error) {
            value = try Pitch::Pitch.Interval(quality.value, Integer(degree))
        } catch {
            return nil
        }
        self.quality = quality
        self.degree = degree
    }

    public init?(semitones: Int, degree: Int) {
        for quality in Quality.allCases {
            if let interval = Interval(quality: quality, degree: degree), interval.semitones == semitones {
                self = interval
                return
            }
        }
        return nil
    }

    public var isCompound: Bool { degree > 8 }

    public var simple: Interval {
        degree <= 8 ? self : Interval(unchecked: quality, degree: (degree - 1) % 7 + 1)
    }

    public var inverted: Interval {
        let simple = Interval(unchecked: quality, degree: (degree - 1) % 7 + 1)
        return Interval(unchecked: simple.degree == 1 ? -simple.value : simple.value.inversion)
    }

    public func isEnharmonic(with other: Interval) -> Bool {
        semitones == other.semitones
    }

    public static func < (lhs: Interval, rhs: Interval) -> Bool {
        (lhs.semitones, lhs.degree) < (rhs.semitones, rhs.degree)
    }

    public var notation: String { "\(quality.notation)\(degree)" }

    public var description: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        return "\(quality) \(formatter.string(from: NSNumber(value: degree)) ?? "\(degree)")"
    }

    public static let P1 = Interval(unchecked: .perfect, degree: 1)
    public static let P4 = Interval(unchecked: .perfect, degree: 4)
    public static let P5 = Interval(unchecked: .perfect, degree: 5)
    public static let P8 = Interval(unchecked: .perfect, degree: 8)
    public static let P11 = Interval(unchecked: .perfect, degree: 11)
    public static let P12 = Interval(unchecked: .perfect, degree: 12)
    public static let P15 = Interval(unchecked: .perfect, degree: 15)
    public static let m2 = Interval(unchecked: .minor, degree: 2)
    public static let m3 = Interval(unchecked: .minor, degree: 3)
    public static let m6 = Interval(unchecked: .minor, degree: 6)
    public static let m7 = Interval(unchecked: .minor, degree: 7)
    public static let m9 = Interval(unchecked: .minor, degree: 9)
    public static let m10 = Interval(unchecked: .minor, degree: 10)
    public static let m13 = Interval(unchecked: .minor, degree: 13)
    public static let m14 = Interval(unchecked: .minor, degree: 14)
    public static let M2 = Interval(unchecked: .major, degree: 2)
    public static let M3 = Interval(unchecked: .major, degree: 3)
    public static let M6 = Interval(unchecked: .major, degree: 6)
    public static let M7 = Interval(unchecked: .major, degree: 7)
    public static let M9 = Interval(unchecked: .major, degree: 9)
    public static let M10 = Interval(unchecked: .major, degree: 10)
    public static let M13 = Interval(unchecked: .major, degree: 13)
    public static let M14 = Interval(unchecked: .major, degree: 14)
    public static let d1 = Interval(unchecked: .diminished, degree: 1)
    public static let d2 = Interval(unchecked: .diminished, degree: 2)
    public static let d3 = Interval(unchecked: .diminished, degree: 3)
    public static let d4 = Interval(unchecked: .diminished, degree: 4)
    public static let d5 = Interval(unchecked: .diminished, degree: 5)
    public static let d6 = Interval(unchecked: .diminished, degree: 6)
    public static let d7 = Interval(unchecked: .diminished, degree: 7)
    public static let d8 = Interval(unchecked: .diminished, degree: 8)
    public static let d9 = Interval(unchecked: .diminished, degree: 9)
    public static let d10 = Interval(unchecked: .diminished, degree: 10)
    public static let d11 = Interval(unchecked: .diminished, degree: 11)
    public static let d12 = Interval(unchecked: .diminished, degree: 12)
    public static let d13 = Interval(unchecked: .diminished, degree: 13)
    public static let d14 = Interval(unchecked: .diminished, degree: 14)
    public static let d15 = Interval(unchecked: .diminished, degree: 15)
    public static let A1 = Interval(unchecked: .augmented, degree: 1)
    public static let A2 = Interval(unchecked: .augmented, degree: 2)
    public static let A3 = Interval(unchecked: .augmented, degree: 3)
    public static let A4 = Interval(unchecked: .augmented, degree: 4)
    public static let A5 = Interval(unchecked: .augmented, degree: 5)
    public static let A6 = Interval(unchecked: .augmented, degree: 6)
    public static let A7 = Interval(unchecked: .augmented, degree: 7)
    public static let A8 = Interval(unchecked: .augmented, degree: 8)
    public static let A9 = Interval(unchecked: .augmented, degree: 9)
    public static let A10 = Interval(unchecked: .augmented, degree: 10)
    public static let A11 = Interval(unchecked: .augmented, degree: 11)
    public static let A12 = Interval(unchecked: .augmented, degree: 12)
    public static let A13 = Interval(unchecked: .augmented, degree: 13)
    public static let A14 = Interval(unchecked: .augmented, degree: 14)
    public static let A15 = Interval(unchecked: .augmented, degree: 15)

    public static let all: [Interval] = [
        .P1, .P4, .P5, .P8, .P11, .P12, .P15,
        .m2, .m3, .m6, .m7, .m9, .m10, .m13, .m14,
        .M2, .M3, .M6, .M7, .M9, .M10, .M13, .M14,
        .d1, .d2, .d3, .d4, .d5, .d6, .d7, .d8, .d9, .d10, .d11, .d12, .d13, .d14, .d15,
        .A1, .A2, .A3, .A4, .A5, .A6, .A7, .A8, .A9, .A10, .A11, .A12, .A13, .A14, .A15,
    ]
}

extension Interval {
    init(unchecked quality: Quality, degree: Int) {
        guard let interval = Interval(quality: quality, degree: degree) else { preconditionFailure() }
        self = interval
    }

    init(unchecked value: Pitch::Pitch.Interval) {
        guard let interval = Interval(value) else { preconditionFailure() }
        self = interval
    }

    init?(_ value: Pitch::Pitch.Interval) {
        guard let quality = Quality(value.quality) else { return nil }
        self.value = value
        self.quality = quality
        self.degree = Int(value.number)
    }
}

extension Interval {

    private enum CodingKeys: String, CodingKey {
        case quality
        case degree
        case semitones
    }

    public init(from decoder: any Decoder) throws {
        let record = try StoredRecord(from: decoder)
        guard let interval = Interval.decode([record])[0] else {
            throw DecodingError.dataCorrupted(
                .init(
                    codingPath: decoder.codingPath,
                    debugDescription: "Cannot make an interval from \(record)."
                )
            )
        }
        self = interval
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(legacyQualityNumber, forKey: .quality)
        try container.encode(degree, forKey: .degree)
        try container.encode(semitones, forKey: .semitones)
    }

    static func decode(_ records: [StoredRecord]) -> [Interval?] {
        let useLegacyNumbers = records.contains { record in
            record.semitones == nil && Interval.fromCurrentNumber(record.quality, degree: record.degree) == nil
        }
        return records.map { record in
            if let semitones = record.semitones {
                return Interval(semitones: semitones, degree: record.degree)
                    ?? Interval.standard(semitones: semitones)
                    ?? Interval.fromLegacyNumber(record.quality, degree: record.degree)
            }
            return useLegacyNumbers
                ? Interval.fromLegacyNumber(record.quality, degree: record.degree)
                : Interval.fromCurrentNumber(record.quality, degree: record.degree)
        }
    }

    private static func fromCurrentNumber(_ number: Int, degree: Int) -> Interval? {
        guard let quality = Quality(rawValue: number) else { return nil }
        return Interval(quality: quality, degree: degree)
    }

    private static func fromLegacyNumber(_ number: Int, degree: Int) -> Interval? {
        let qualities: [Quality] = [.diminished, .perfect, .minor, .major, .augmented]
        guard qualities.indices.contains(number) else { return nil }
        return Interval(quality: qualities[number], degree: degree)
    }

    private static func standard(semitones: Int) -> Interval? {
        guard semitones >= 0 else { return nil }
        let spellings: [Interval] = [.P1, .m2, .M2, .m3, .M3, .P4, .d5, .P5, .m6, .M6, .m7, .M7]
        let simple = spellings[semitones % 12]
        return Interval(quality: simple.quality, degree: simple.degree + (semitones / 12) * 7)
    }

    private var legacyQualityNumber: Int {
        switch quality {
        case .doublyDiminished, .diminished: return 0
        case .perfect: return 1
        case .minor: return 2
        case .major: return 3
        case .augmented, .doublyAugmented: return 4
        }
    }
}
