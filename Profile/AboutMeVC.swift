//
//  AboutMeVC.swift
//  Puur
//
//  Created by Admin on 12/01/21.
//

import IQKeyboardManagerSwift

class AboutMeVC: BaseVC {

    //MARK:- IBOutlets
    //====================
    @IBOutlet private weak var aboutMeTextView: IQTextView!
    @IBOutlet private weak var saveBtn: UIButton!
    @IBOutlet weak var textviewHeight: NSLayoutConstraint!
    
    @IBOutlet weak var svBtn: UIButton!
    //MARK:- Varibles
    //=================
    var placeholderLabel: UILabel!
    var viewModel = EditAccountInfoVM()
    var tvPlaceholder: String! = "Tell us a little bit about yourself, so your PUUR pals can get to know you better."
    var isPopVc: Bool = true
    
    //MARK:- View Life Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        aboutMeTextView.delegate = self
        svBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(18)
        aboutMeTextView.placeholder = tvPlaceholder
        aboutMeTextView.textColor = UIColor.black
        aboutMeTextView.font = AppFonts.SourceSansProRegular.withSize(17)
        aboutMeTextView.text = UserModel.main.aboutMe
        saveBtn.isEnabled = !UserModel.main.aboutMe.isEmpty
        saveBtn.setTitleColor(UserModel.main.aboutMe.isEmpty ? .gray : .black, for: .normal)
        textviewHeight.constant = self.aboutMeTextView.contentSize.height

    }
    
    //MARK:- IBActions
    //==================
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func saveTapped(_ sender: UIButton) {
        if let aboutMe = aboutMeTextView.text {
            viewModel.editAccount(params: [ApiKey.aboutMe : aboutMe], complition: {(success) in
                if (success){
                    if self.isPopVc {
                        self.pop()
                        self.isPopVc = !self.isPopVc
                    }
                }
            })
        }
    }
    
}

extension AboutMeVC : UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        saveBtn.isEnabled = !newText.isEmpty
        saveBtn.setTitleColor(newText.isEmpty ? .gray : .black, for: .normal)
        if self.aboutMeTextView.contentSize.height <= 38{
            textviewHeight.constant = 100
        }else{
            textviewHeight.constant = self.aboutMeTextView.contentSize.height
        }
        return true
    }
}
