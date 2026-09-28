
import UIKit
import SkyFloatingLabelTextField

protocol CustomTextFieldDelegate: class {
    func didBegin(_ txtField : UITextField)
    func endEidting(_ txtField : UITextField)
    func textFieldUpdate(_ txtField : UITextField)
    func didBeginEditing(_ txtField : UITextField)
    func shouldReturn(_ txtField : UITextField)
}

extension CustomTextFieldDelegate {
    func didBegin(_ txtField : UITextField) {}
    func endEidting(_ txtField : UITextField) {}
    func textFieldUpdate(_ txtField : UITextField) {}
    func didBeginEditing(_ txtField : UITextField) {}
    func shouldReturn(_ txtField : UITextField){ }
}

enum KeyboardType {
    case defaultType
    case email
    case number
    case password
    case name
}

class CustomTextFieldView: UIView{
    
    // MARK: - IBOutlets
    //=====================================
    @IBOutlet weak var textFieldTop: NSLayoutConstraint!
    @IBOutlet weak var customView: UIView!
    @IBOutlet weak var commonTextField: SkyFloatingLabelTextField!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet var mainContentView: CustomTextFieldView!
    
    
    // MARK: - Variables
    //==================
    let xibName = "CustomTextFieldView"
    weak var delegate : CustomTextFieldDelegate?

    
    // MARK: - Lifecycle
    //====================================
    override func awakeFromNib() {
        super.awakeFromNib()
        self.initialSetup()
        self.errorLabel.isHidden = true
        textFieldTop.constant = -5
        customView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(openTextField))
        tap.numberOfTapsRequired = 1
        customView.addGestureRecognizer(tap)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    @objc func openTextField(){
        commonTextField.becomeFirstResponder()
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        customView.borderColor = AppColors.pureBlack
        customView.borderWidth = 1
    }

    
    // MARK: - Functions
    //====================================
    func commonInit() {
        Bundle.main.loadNibNamed(xibName, owner: self, options: nil)
        mainContentView.fixInView(self)
    }
    
    private func initialSetup() {
        self.commonTextField.titleFont = AppFonts.SourceSansProRegular.withSize(12)
        commonTextField.titleColor = AppColors.rgb35_31_32_opacity_6
        commonTextField.placeholderColor = AppColors.rgb35_31_32_opacity_7
        commonTextField.placeholderFont = AppFonts.SourceSansProRegular.withSize(13)
        commonTextField.font = AppFonts.SourceSansProRegular.withSize(13)
        commonTextField.selectedTitleColor = AppColors.textfieldText
        commonTextField.disabledColor = AppColors.rgb35_31_32_opacity_6
        commonTextField.textColor = AppColors.rgb35_31_32
        errorLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        self.delegate?.didBegin(self.commonTextField)
    }
    
    func setupTextField(vc: UIViewController & UITextFieldDelegate, placeholder: String, textfieldType: KeyboardType) {
        commonTextField.delegate = vc
        commonTextField.autocorrectionType = .no
        commonTextField.autocapitalizationType = .none
        commonTextField.placeholder = placeholder
        commonTextField.title = placeholder
        commonTextField.selectedTitle = placeholder
        commonTextField.inputView = nil
        switch textfieldType {
        case .email:
            commonTextField.autocapitalizationType = .none
            commonTextField.keyboardType = .emailAddress
            commonTextField.returnKeyType = .next
        case .number:
            commonTextField.keyboardType = .numberPad
        case .password:
            commonTextField.setupPasswordTextFields()
            commonTextField.keyboardType = .default
        case .name:
            commonTextField.autocapitalizationType = .sentences
            commonTextField.keyboardType = .alphabet
        default:
            commonTextField.keyboardType = .default
        }
    }
}

extension UIView {
    
    func fixInView(_ container: UIView!) -> Void {
        self.translatesAutoresizingMaskIntoConstraints = false;
        self.frame = container.frame;
        container.addSubview(self);
        NSLayoutConstraint(item: self, attribute: .leading, relatedBy: .equal, toItem: container, attribute: .leading, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .trailing, relatedBy: .equal, toItem: container, attribute: .trailing, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .top, relatedBy: .equal, toItem: container, attribute: .top, multiplier: 1.0, constant: 0).isActive = true
        NSLayoutConstraint(item: self, attribute: .bottom, relatedBy: .equal, toItem: container, attribute: .bottom, multiplier: 1.0, constant: 0).isActive = true
    }
}
