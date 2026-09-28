//
//  QuestionSelCells.swift
//  Puur
//
//  Created by Admin on 30/03/23.
//

import UIKit

class QuestionSelCells: UITableViewCell {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var mainBackView: UIView!
    @IBOutlet weak var questionSelView: UIView!
    @IBOutlet weak var newQuesView: UIView!
    @IBOutlet weak var oldQuesView: UIView!
    @IBOutlet weak var oldQuesBtn: UIButton!
    @IBOutlet weak var newQuesBtn: UIButton!
    @IBOutlet weak var msgLabel: UILabel!
    @IBOutlet weak var msgLabel2: UILabel!
    
    @IBOutlet weak var puur1: UILabel!
    @IBOutlet weak var puurPls: UILabel!
    @IBOutlet weak var newPuurBack: UIView!
    @IBOutlet weak var oldPuurBAck: UIView!
    @IBOutlet weak var patientMsgLabel: UILabel!
    //MARK:- PROPERTIES
    //================
    var oldQuesTap:(()->Void)?
    var newQuesTap:(()->Void)?
    
    //MARK:- CELL LIFE CYCLE
    //======================
    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundViewShadows(sView: newQuesView)
        backgroundViewShadows(sView: oldQuesView)
        
        msgLabel.attributedText = setSttibutes(text: "Surprise\nCompassionate\nQuestions")
        msgLabel2.attributedText = setSttibutes(text: "Five\nCompassionate\nQuestions")
        patientMsgLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        
        let myMutableString = NSMutableAttributedString(string: "PUUR +", attributes: [NSAttributedString.Key.font :AppFonts.SourceSansProBold.withSize(26)])
        myMutableString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.red, range: NSRange(location:5,length:1))
        puurPls.attributedText = myMutableString
        puur1.font = AppFonts.SourceSansProBold.withSize(26)
    }
    
    //MARK:- FUNCTIONS
    //===============
    private func backgroundViewShadows(sView:UIView) {
        sView.layer.cornerRadius = 3.0;
        sView.layer.masksToBounds = false
        sView.layer.shadowOffset = .zero
        sView.layer.shadowColor = UIColor.lightGray.cgColor
        sView.layer.shadowRadius = 8
        sView.layer.shadowOpacity = 0.4
    }
    
    @IBAction func newQuesBtnTap(_ sender: UIButton) {
        guard let newQuesTap = newQuesTap else { return  }
        newQuesTap()

    }
    
    @IBAction func oldQuesBtnTap(_ sender: UIButton) {
        oldQuesBtn.backgroundColor = AppColors.paleGreyForPuur
        guard let oldQuesTap = oldQuesTap else { return  }
        oldQuesTap()

    }
}


//MARK:- IBACTIONS
//===============
extension QuestionSelCells{
    func setSttibutes(text:String) -> NSAttributedString{
        let textFont = AppFonts.SourceSansProRegular.withFixedSizeTwenty()
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .left
        paragraphStyle.paragraphSpacing = 0.25 * (textFont.lineHeight)
        let attributes = [NSAttributedString.Key.font: textFont as Any,
                          NSAttributedString.Key.paragraphStyle: paragraphStyle]
        let attrText = NSAttributedString(string: text, attributes: attributes)
        return attrText
    }
}
