//
//  Interval.swift
//  MusicTheory
//
//  Created by Cem Olcay on 22.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

extension Interval {
    struct StoredRecord: Decodable {
        let quality: Int
        let degree: Int
        let semitones: Int?
    }
}

extension Interval.StoredRecord: CustomStringConvertible {
    var description: String {
        "quality: \(quality), degree: \(degree), semitones: \(semitones.map(String.init) ?? "none")"
    }
}
