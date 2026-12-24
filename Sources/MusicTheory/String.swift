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
    func firstMatch(of pattern: String) -> [String]? {
        do {
            let expression = try NSRegularExpression(pattern: pattern)
            guard let match = expression.firstMatch(in: self, range: NSRange(0..<count)) else { return nil }
            let groups = (1..<match.numberOfRanges).compactMap { group in
                Range(match.range(at: group), in: self).map { String(self[$0]) }
            }
            return groups.count == match.numberOfRanges - 1 ? groups : nil
        } catch {
            preconditionFailure()
        }
    }
}
