//
//  ResetPasswordVC.swift
//  Puur
//
//  Created by Admin on 18/11/20.
//

import UIKit

class ResetPasswordVC: BaseVC {

    //MARK:- Varibles
    //=================
    let text = LocalizedString.backToLogin.localized
    
    //MARK:- Outlets
    //================
    @IBOutlet weak var enterPasswordField: UITextField!
    @IBOutlet weak var confirmPasswordField: UITextField!
    @IBOutlet weak var loginLabel: UILabel!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    
    //MARK:- View Life Cycle method
    //==============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addKeyBoardObserver()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObserver()
    }
    
    //MARK:- IBActions
    //===================
    @IBAction func nextTapped(_ sender: UIButton) {
        
    }
}

//MARK:- Private Functions
//=========================
extension ResetPasswordVC {
    private func initialSetup() {
        setupLoginAttributedText()
    }
    
    private func setupLoginAttributedText() {
        loginLabel.text = text
        self.loginLabel.textColor =  UIColor.black
        let underlineAttriString = NSMutableAttributedString(string: text)
        let range1 = (text as NSString).range(of: LocalizedString.logIn.localized)
        underlineAttriString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.font, value: UIFont.init(name: AppFonts.PlayfairDisplay_Bold.rawValue, size: 15)!, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.foregroundColor, value: AppColors.blackThree, range: range1)
        loginLabel.attributedText = underlineAttriString
        loginLabel.isUserInteractionEnabled = true
        loginLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        let termsRange = (text as NSString).range(of: LocalizedString.logIn.localized)
        if gesture.didTapAttributedTextInLabel(label: loginLabel, inRange: termsRange) {
            printDebug("Tapped Login")
        }else {
            printDebug("Tapped none")
        }
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension ResetPasswordVC {
    func addKeyBoardObserver(){
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillHide(_:)),
                                               name:  UIResponder.keyboardWillHideNotification,
                                               object: nil)
    }
    
    func removeKeyboardObserver(){
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillHideNotification,
                                                  object: nil)
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillShowNotification,
                                                  object: nil)
        
    }
    
    @objc func keyboardWillShow(_ sender: Notification) {
        if let keyboardSize = (sender.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            
            UIView.animate(withDuration: 0.33, animations: {
                self.viewBottomConstraint.constant = keyboardSize.height
                self.view.layoutIfNeeded()
            }, completion: { (true) in
            })
        }
    }
    
    @objc func keyboardWillHide(_ sender: Notification) {
        
        UIView.animate(withDuration: 0.0, animations: {
            self.viewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
}
