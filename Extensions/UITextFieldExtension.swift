//
//  UITextFieldExtension.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit

extension UITextField {
    
    
    ///Sets and gets if the textfield has secure text entry
    var isSecureText: Bool {
        get {
            return self.isSecureTextEntry
        }
        set {
            let font = self.font
            self.isSecureTextEntry = newValue
            if let text = self.text {
                self.text = ""
                self.text = text
            }
            self.font = nil
            self.font = font
            self.contentVerticalAlignment = UIControl.ContentVerticalAlignment.center
        }
    }
    
    // SET IMAGE TO RIGHT VIEW
    //=========================
    func setImageToRightView(img: UIImage, size: CGSize?) {
        
        self.rightViewMode = .always
        let rightImage = UIImageView(image: img)
        self.rightView = UIView()
        rightImage.contentMode = UIView.ContentMode.center
        if let imgSize = size {
            self.rightView?.frame.size = imgSize
        } else {
            self.rightView?.frame.size = CGSize(width: 20, height: self.frame.height)
        }
        rightImage.frame = self.rightView!.frame
        self.rightView = rightImage
    }
    
    func textFieldView(rightView: Bool, leftView: Bool, image: UIImage) {
        
        let imageView = UIImageView(image: image)
        if let size = imageView.image?.size {
            imageView.frame = CGRect(x: 0, y: 0, width: size.width + 10, height: size.height)
        }
        imageView.contentMode = .center
        if rightView {
            self.rightView = imageView
            self.rightView?.isUserInteractionEnabled = false
        }
        if leftView {
            self.leftView = imageView
            self.leftView?.isUserInteractionEnabled = false
        }
        
        self.rightViewMode = .always
    }
    
    // SET BUTTON TO RIGHT VIEW
    //=========================
    func setButtonToRightView(btn: UIButton, selectedImage: UIImage?, normalImage: UIImage?, size: CGSize?, mode: UITextField.ViewMode = UITextField.ViewMode.always) {
        
        self.rightViewMode = mode
        self.rightView = btn
        
        btn.isSelected = false
        if let selectedImg = selectedImage { btn.setImage(selectedImg, for: .selected) }
        if let unselectedImg = normalImage { btn.setImage(unselectedImg, for: .normal) }
        if let btnSize = size {
            self.rightView?.frame.size = btnSize
        } else {
            self.rightView?.frame.size = CGSize(width: btn.intrinsicContentSize.width+10, height: self.frame.height)
        }
    }
    
    // SET VIEW TO RIGHT VIEW
    //=========================
    func setViewToRightView(view: UIView, size: CGSize?) {
        
        self.rightViewMode = .always
        self.rightView = view
        
        if let btnSize = size {
            self.rightView?.frame.size = btnSize
        } else {
            self.rightView?.frame.size = CGSize(width: view.intrinsicContentSize.width+10, height: self.frame.height)
        }
    }
    
    /// CREATE DATE PICKER
    //=========================
    func createDatePicker(start: Date?, end: Date?, current: Date, didSelectDate: @escaping ((Date) -> Void)) {
        
        guard inputView == nil else { return }
        
        var datePicker = UIDatePicker()
        
        // DatePicker
        datePicker = UIDatePicker(frame: CGRect(x: 0, y: 0, width: UIDevice.width, height: 216))
        datePicker.backgroundColor = UIColor.white
        datePicker.datePickerMode = UIDatePicker.Mode.date
        datePicker.minimumDate = start
        datePicker.maximumDate = end
        datePicker.setDate(current, animated: true)
        self.inputView = datePicker
        
        // ToolBar
        let toolBar = UIToolbar()
        toolBar.barStyle = .default
        toolBar.isTranslucent = true
        toolBar.tintColor = UIColor.black
        toolBar.sizeToFit()
        
        // Adding Button ToolBar
        let doneButton = UIBarButtonItem(title: "Done", style: .plain) { (_) in
            
            self.text = datePicker.date.convertToString()
            self.resignFirstResponder()
            
            didSelectDate(datePicker.date)
        }
        
        let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain) { (_) in
            self.resignFirstResponder()
        }
        toolBar.setItems([cancelButton, spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        self.inputAccessoryView = toolBar
    }
    
    func setAttributedPlaceholder(placeHolder: String, font: UIFont, placeHolderColor: UIColor) {
        self.attributedPlaceholder = NSAttributedString(string: placeHolder, attributes: [NSAttributedString.Key.font: font, NSAttributedString.Key.foregroundColor: placeHolderColor])
    }
    
    func setAttributedText(atributedtext: String, font: UIFont, placeHolderColor: UIColor) {
        //        self.attributedText = NSAttributedString(string: placeHolder, attributes: [NSAttributedString.Key.font: font, NSAttributedString.Key.foregroundColor: placeHolderColor])
        
        guard let labelString = self.text else { return }
        self.textColor = AppColors.white
        let main_string = labelString as NSString
        //let range = main_string.range(of: atributedText)
        
        var  attribute = NSMutableAttributedString.init(string: main_string as String)
        if let labelAttributedString = self.attributedText {
            attribute = NSMutableAttributedString.init(attributedString: labelAttributedString)
        } 
        if let regularExpression = try? NSRegularExpression(pattern: atributedtext, options: .caseInsensitive) {
            let matchedResults = regularExpression.matches(in: labelString, options: [], range: NSRange(location: 0, length: labelString.count))
            for matched in matchedResults {
                attribute.addAttribute(NSAttributedString.Key.foregroundColor, value: placeHolderColor, range: matched.range)
                
                attribute.addAttribute(NSAttributedString.Key.font, value: font, range: matched.range)
                
            }
        }
        // attribute.addAttribute(NSBaselineOffsetAttributeName, value: 0, range: range)
        self.attributedText = attribute
    }
    
    func setupPasswordTextField() {
        
        self.keyboardType = .asciiCapable
        self.isSecureTextEntry = self.isSecureText
        
        let showButton = UIButton()
        showButton.addTarget(self, action: #selector(self.showButtonTapped(_:)), for: .touchUpInside)
        self.setButtonToRightView(btn: showButton, selectedImage: #imageLiteral(resourceName: "icPasswordShowActive"), normalImage: #imageLiteral(resourceName: "icPasswordShowInactive"), size: CGSize(width: 20, height: 15), mode: .always)
    }
    
    /// Show Button Tapped
    @objc private func showButtonTapped(_ btn: UIButton) {
        btn.isSelected = !btn.isSelected
        self.isSecureText = !self.isSecureText
    }
    
    func setBottomBorder(color:UIColor){
        let bottomLine = CALayer()
        bottomLine.frame = CGRect(x: 0.0, y: self.frame.height - 1, width: self.frame.width, height: 1.0)
        bottomLine.backgroundColor = color.cgColor
        self.borderStyle = UITextField.BorderStyle.none
        self.layer.addSublayer(bottomLine)
    }
    
    func setupPasswordTextFields(showEye: Bool = true) {
        if showEye {
            self.isSecureText = true
            self.keyboardType = .asciiCapable
            self.isSecureTextEntry = self.isSecureText
            
            let showButton = UIButton()
            showButton.addTarget(self, action: #selector(self.showButtonTapp(_:)), for: .touchUpInside)
            //showButton.frame = CGRect(x: 0, y: 0, width: 50, height: 25)
            let attrs = [
                NSAttributedString.Key.font : AppFonts.SourceSansProBold.withDefaultSize(),
                NSAttributedString.Key.foregroundColor : UIColor.black,
                NSAttributedString.Key.underlineStyle : 1] as [NSAttributedString.Key : Any]
            let text = showButton.isSelected ? "Hide" : "Show"
            let attributedString = NSMutableAttributedString(string:"")
            let buttonTitleStr = NSMutableAttributedString(string: text, attributes:attrs)
            attributedString.append(buttonTitleStr)
            showButton.setAttributedTitle(attributedString, for: .normal)
            let attributedStringg = NSMutableAttributedString(string:"")
            let buttonTitleString = NSMutableAttributedString(string:"Hide", attributes:attrs)
            attributedStringg.append(buttonTitleString)
            showButton.setAttributedTitle(attributedStringg, for: .selected)
            self.rightView = UIView()
            let fontSize =  UIFont.preferredFont(forTextStyle: .body)
            if fontSize.pointSize > 18.0{
                showButton.frame = CGRect(x: 0, y: (self.centerY - 9.5) , width: 50, height: 25)
            }else{
                showButton.frame = CGRect(x: 0, y: (self.centerY - 12.5) , width: 50, height: 25)
            }
            self.rightView?.addSubview(showButton)
            self.rightView?.clipsToBounds = true
            showButton.titleLabel?.textAlignment = .right
            self.rightViewMode = .always
            self.rightView?.widthAnchor.constraint(equalToConstant: 43).isActive = true
            
            if #available(iOS 15.0, *) {
                var config = UIButton.Configuration.plain()
                config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
                showButton.configuration = config
                showButton.tintColor = .clear
            } else {
                showButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
                showButton.tintColor = .clear
            }
            
            showButton.setTitle("Show", for: .normal)
            showButton.setTitle("Hide", for: .selected)
            
            
            showButton.titleLabel?.font = AppFonts.SourceSansProBold.withDefaultSize()
            showButton.setTitleColor(.black, for: .normal)
            
            
        } else {
            self.isSecureText = false
            self.keyboardType = .asciiCapable
            self.isSecureTextEntry = self.isSecureText
            
            let showButton = UIButton()
            self.setButtonToRightView(btn: showButton, selectedImage: UIImage(), normalImage: UIImage(), size: CGSize(width: 20, height: 20), mode: .always)
        }
    }
    
    /// Show Button Tapped
    @objc private func showButtonTapp(_ btn: UIButton) {
        btn.isSelected = !btn.isSelected
        self.isSecureText = !self.isSecureText
    }
    
    func fullTextWith(range: NSRange, replacementString: String) -> String? {
        
        if let fullSearchString = self.text, let swtRange = Range(range, in: fullSearchString) {
            
            return fullSearchString.replacingCharacters(in: swtRange, with: replacementString)
        }
        
        return nil
    }
    
}

private var __maxLengths = [UITextField: Int]()

extension UITextField {
    
    @IBInspectable var maxLength: Int {
        get {
            guard let l = __maxLengths[self] else {
                return 150
            }
            return l
        }
        set {
            __maxLengths[self] = newValue
            addTarget(self, action: #selector(fix), for: .editingChanged)
        }
    }
    
    @objc func fix(textField: UITextField) {
        let t = textField.text
        textField.text = t?.safelyLimitedTo(length: maxLength)
    }
    
}

extension String {
    func safelyLimitedTo(length n: Int) -> String {
        if (self.count <= n) {
            return self
        }
        return String( Array(self).prefix(upTo: n) )
    }
}



class PasswordTextField: UITextField {

    private let rightPadding: CGFloat = 50

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: UIEdgeInsets(top: 0, left: 12, bottom: 0, right: rightPadding))
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: UIEdgeInsets(top: 0, left: 12, bottom: 0, right: rightPadding))
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: UIEdgeInsets(top: 0, left: 12, bottom: 0, right: rightPadding))
    }
}
