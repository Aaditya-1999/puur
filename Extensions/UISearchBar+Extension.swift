//
//  UISearchBar+Extension.swift
//  Created by Admin on 17/06/2020.
//

import UIKit

//UISearch bar extension
extension UISearchBar {

    func removeSearchIcon() {
        let clrChange = subviews.flatMap { $0.subviews }
        guard let sc = (clrChange.filter { $0 is UITextField }).first as? UITextField else { return }
        sc.leftView = nil
        sc.leftViewMode = .never
    }

    func setTextFieldFont(font: UIFont) {
        guard let textFieldInsideSearchBar = self.value(forKey: "searchField") as? UITextField else {return}
        textFieldInsideSearchBar.font = font
    }

    func setTextFieldTextColor(color: UIColor) {
        guard let textFieldInsideSearchBar = self.value(forKey: "searchField") as? UITextField else {return}
        textFieldInsideSearchBar.textColor = color
    }

    func setTextFieldBackgroundColor(color: UIColor) {
        guard let textFieldInsideSearchBar = self.value(forKey: "searchField") as? UITextField else {return}
        textFieldInsideSearchBar.backgroundColor = color
    }
}
