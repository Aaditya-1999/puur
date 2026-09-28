//
//  JSONManager.swift
//  Created by Admin on 17/06/2020.
//

import Foundation

struct JSONManager {

    private static var applicationDocumentsDirectory: String? {
        let paths = NSSearchPathForDirectoriesInDomains(FileManager.SearchPathDirectory.documentDirectory, FileManager.SearchPathDomainMask.userDomainMask, true)
        return paths.first
    }

    private static var mockDataPath: String? {
        guard let basePath = JSONManager.applicationDocumentsDirectory else {
            return .none
        }
        return basePath.appendingFormat("/info.plist")
    }

    static func save(_ array: NSArray) {

        guard let path = mockDataPath else { return }
        array.write(toFile: path, atomically: true)

        assert(FileManager.default.fileExists(atPath: path))
    }
    
    static func readArray() -> NSArray? {
          guard let path = mockDataPath else { return .none }
          return NSArray(contentsOfFile: path)
      }

      static func readDicionary() -> NSDictionary? {
          guard let path = mockDataPath else { return .none }
          return NSDictionary(contentsOfFile: path)
      }

}
