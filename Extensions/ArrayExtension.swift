//
//  ArrayExtention.swift
//  Created by Admin on 17/06/2020.
//

import Foundation

extension Array where Element: Equatable {

    ///Removes a given object from array if present. otherwise does nothing
    mutating func removeObject(_ object: Iterator.Element) {
        if let index = self.firstIndex(of: object) {
            self.remove(at: index)
        }
    }

    ///Removes an array of objects
    mutating func removeObjects(array: [Element]) {
        for object in array {
            self.removeObject(object)
        }
    }

    ///Removes all null values present in an Array
    mutating func removeNullValues() {
        self = self.compactMap { $0 }
    }

    ///Returns a sub array within the range
    subscript(range: Range<Int>) -> Array {

        var array = [Element]()

        let min = range.lowerBound
        let max = range.upperBound

        for i in min..<max {
            array += [self[i]]
        }
        return array
    }
}

extension Array where Element: Numeric {
    /// Returns the total sum of all elements in the array
    var total: Element { return reduce(0, +) }
}

extension Array where Element: BinaryInteger {
    /// Returns the average of all elements in the array
    var average: Double {
        return isEmpty ? 0: Double(Int(total)) / Double(count)
    }
}

extension Array where Element: FloatingPoint {
    /// Returns the average of all elements in the array
    var average: Element {
        return isEmpty ? 0: total / Element(count)
    }
}

extension Array where Element: Hashable {
    func removingDuplicates() -> [Element] {
        var addedDict = [Element: Bool]()
        return filter {
            addedDict.updateValue(true, forKey: $0) == nil
        }
    }
    mutating func removeDuplicates() {
        self = self.removingDuplicates()
    }
}

