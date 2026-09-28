//
//  NSObjectExtension.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit

 extension NSObject {

    ///Retruns the name of the class
    class var className: String {
        return NSStringFromClass(self).components(separatedBy: ".").last!
    }
    ///Retruns the name of the class
    var className: String {
        return NSStringFromClass(type(of: self)).components(separatedBy: ".").last!
    }
}
