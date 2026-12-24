//
//  NoteValue.swift
//  MusicTheory iOS
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public struct NoteValueType: Codable, Hashable, CustomStringConvertible, Sendable {
    public var rate: Double

    public var description: String

    public init(rate: Double, description: String) {
        self.rate = rate
        self.description = description
    }
}

extension NoteValueType {
    public static let sixteenBars = NoteValueType(rate: 16.0, description: "16 Bars")
    public static let eightBars = NoteValueType(rate: 8.0, description: "8 Bars")
    public static let fourBars = NoteValueType(rate: 4.0, description: "4 Bars")
    public static let twoBars = NoteValueType(rate: 2.0, description: "2 Bars")
    public static let oneBar = NoteValueType(rate: 1.0, description: "1 Bar")
    public static let doubleWhole = NoteValueType(rate: 2.0, description: "2/1")
    public static let whole = NoteValueType(rate: 1.0, description: "1/1")
    public static let half = NoteValueType(rate: 1.0 / 2.0, description: "1/2")
    public static let quarter = NoteValueType(rate: 1.0 / 4.0, description: "1/4")
    public static let eighth = NoteValueType(rate: 1.0 / 8.0, description: "1/8")
    public static let sixteenth = NoteValueType(rate: 1.0 / 16.0, description: "1/16")
    public static let thirtysecond = NoteValueType(rate: 1.0 / 32.0, description: "1/32")
    public static let sixtyfourth = NoteValueType(rate: 1.0 / 64.0, description: "1/64")

    public static let all: [NoteValueType] = [
        .sixteenBars, .eightBars, .fourBars, .twoBars, .oneBar,
        .doubleWhole, .whole, .half, .quarter, .eighth,
        .sixteenth, .thirtysecond, .sixtyfourth,
    ]
}
