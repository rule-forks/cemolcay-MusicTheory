//
//  NoteName.swift
//  MusicTheory
//
//  Created by Cem Olcay on 21.06.2018.
//  Copyright © 2018 cemolcay. All rights reserved.
//
//  https://github.com/cemolcay/MusicTheory
//

internal import Foundation

extension String {
    func firstMatch<Value>(of pattern: String, _ read: ((Int) -> Substring?) -> Value?) -> Value? {
        do {
            let expression = try NSRegularExpression(pattern: pattern)
            guard let match = expression.firstMatch(in: self, range: NSRange(0..<count)) else { return nil }
            return read { number in Range(match.range(at: number), in: self).map { self[$0] } }
        } catch {
            preconditionFailure()
        }
    }
}
