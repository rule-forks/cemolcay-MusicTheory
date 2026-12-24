//
//  NoteValue.swift
//  MusicTheory iOS
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

public struct NoteValue: Codable, Hashable, Equatable, CustomStringConvertible, Sendable {
    public var type: NoteValueType

    public var modifier: NoteModifier

    public init(type: NoteValueType, modifier: NoteModifier = .default) {
        self.type = type
        self.modifier = modifier
    }
}

extension NoteValue {
    public var rate: Double {
        return type.rate * modifier.multiplier
    }

    public var description: String {
        return "\(type)\(modifier)"
    }
}

public func / (noteValue: NoteValue, noteValueType: NoteValueType) -> Double {
    return noteValue.rate / noteValueType.rate
}
