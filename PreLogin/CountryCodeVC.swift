//
//  CountryCodeVC.swift
//  Puur
//
//  Created by Admin  on 18/05/23.
//

//MARK:- Get Selected Country Code
//================================
protocol SetCountryCodeDelegate : AnyObject {
    func setCountryCode(country_info: JSONDictionary)
}

//MARK:- CountryCodeVC Class
//==========================
class CountryCodeVC: BaseVC {
    
    //MARK:- Properties
    //=================
    var countryInfo         = JSONDictionaryArray()
    var filteredCountryList = JSONDictionaryArray()
    weak var delegate       : SetCountryCodeDelegate!
    
    //MARK:- @IBOutlets
    //=================
    @IBOutlet weak var countryCodeTableView     : UITableView!
    @IBOutlet weak var searchBarTF              : UITextField!
    @IBOutlet weak var searchBarView            : UIView!
    @IBOutlet weak var blurView                 : UIView!
    @IBOutlet weak var popupView                : UIView!
    
    //MARK:- View Life Cycle
    //======================
    override func viewDidLoad() {
        super.viewDidLoad()
        self.initialSetup()
        initialAnimation()
        startAnimation()
    }
    
    //MARK:- @IBActions
    //=================
    @IBAction func searchEditingChanged(_ sender: UITextField) {
        
        let filter = self.countryInfo.filter({ ($0["name"] as? String ?? "").localizedCaseInsensitiveContains(sender.text!) || ($0["dial_code"] as? String ?? "").localizedCaseInsensitiveContains(sender.text!)
        })
        
        self.filteredCountryList = filter
        
        if sender.text == "" {
            self.filteredCountryList = self.countryInfo
        }
        
        if filteredCountryList.isEmpty {
            settingEmptyDataSet()
        } else {
            countryCodeTableView.backgroundView = nil
            self.countryCodeTableView.restore()
        }
        self.countryCodeTableView.reloadData()
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        
        if let _ = event?.touches(for: blurView) {
            self.dismiss(animated: true)
        }
    }
}

//MARK: Extension for private methods
//===================================
extension CountryCodeVC {
    
    private func initialSetup() {
        
        self.countryCodeTableView.delegate = self
        self.countryCodeTableView.dataSource = self
        self.popupView.round(radius: 6)
        self.searchBarView.round(radius: self.searchBarView.height / 2)
        self.searchBarView.backgroundColor = UIColor(red: 248, green: 247, blue: 247, alpha: 1)
        self.searchBarTF.font = AppFonts.PlayfairDisplay_Medium.withSize(17)
        self.searchBarTF.placeholder = "Search"
        self.searchBarTF.textColor = UIColor.black
//        self.searchBarTF.backgroundColor = .clear
        self.searchBarTF.textFieldView(rightView: false, leftView: true, image: #imageLiteral(resourceName: "icSearch"))
        self.readJson()
        self.searchBarTF.clearButtonMode = .whileEditing
    }
    
    private func initialAnimation() {
        self.popupView.transform = CGAffineTransform(translationX: 0, y: UIScreen.main.bounds.height)
        self.blurView.backgroundColor = .white.withAlphaComponent(0.6)
    }
    
    private func startAnimation() {
        
        UIView.animate(withDuration: 0.5,
                       delay: 0.0,
                       options: .curveEaseInOut,
                       animations: {
                        self.popupView.transform = .identity
                        self.blurView.backgroundColor = .white.withAlphaComponent(0.9)
        },
                       completion: { (isDone) in
        })
    }
    
    func reverseAnimation() {
        
        CommonFunctions.delay(delay: 0.8) {
            self.view.removeFromSuperview()
            self.removeFromParent()
        }
        
        UIView.animate(withDuration: 0.5,
                       delay: 0.0,
                       options: UIView.AnimationOptions.curveEaseInOut,
                       animations: {
                        
                        self.popupView.transform = CGAffineTransform(translationX: 0, y: UIDevice.height)
            self.blurView.backgroundColor = .white.withAlphaComponent(0.6)
            //AppColors.backgroundWhite.withAlphaComponent(0.6)
        },
                       completion: { (isDone) in
                        
        })
    }
    
    private func readJson() {
        
        let file = Bundle.main.path(forResource: "CountryCodeData", ofType: "json")
        let data = try? Data(contentsOf: URL(fileURLWithPath: file!))
        
        let jsonData = try? JSONSerialization.jsonObject(with: data!, options: []) as? JSONDictionaryArray
        
        self.countryInfo = jsonData!
        self.filteredCountryList = jsonData!
        self.countryCodeTableView.reloadData()
    }
    
    //MARK:- settingEmptyDataSet method
    //=================================
    private func settingEmptyDataSet() {
        let placeholder = "No record found."
        self.countryCodeTableView.setEmptyMessage(placeholder, isList: false)
    }
}

//MARK: Extension: for UITableView Delegate and DataSource
//========================================================
extension CountryCodeVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.filteredCountryList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueCell(with: CountryCodeCell.self)
        let info = self.filteredCountryList[indexPath.row]
        cell.populateView(info: info)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let info = self.filteredCountryList[indexPath.row]
        self.delegate.setCountryCode(country_info: info)
        self.dismiss(animated: true)//reverseAnimation()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 40
    }
}

//MARK: CountryCodeCell Prototype Cell class
//==========================================
class CountryCodeCell: UITableViewCell {
    
    //MARK: @IBOutlet
    //===============
    @IBOutlet weak var countryFlag: UIImageView!
    @IBOutlet weak var countryName: UILabel!
    @IBOutlet weak var countryCodeLabel: UILabel!
    @IBOutlet weak var flagRoundView: UIView!
    
    //MARK: cell life cycle
    //=====================
    override func awakeFromNib() {
        super.awakeFromNib()
        self.initialSetUp()
    }
    
    //MARK: initial setup
    //===================
    func initialSetUp() {
        
        //self.countryCodeLabel.textColor = AppColors.appBlack
//        self.countryName.textColor = AppColors.appBlack
        countryName.font = AppFonts.PlayfairDisplay_Medium.withSize(17)
        countryCodeLabel.font = AppFonts.PlayfairDisplay_Medium.withSize(17)
    }
    
    //MARK: Populate cell method
    //==========================
    func populateView(info: JSONDictionary) {
        
        guard let code = info["dial_code"] as? String else { return }
        guard let name = info["name"] as? String else { return }
        guard let shortName = info["code"] as? String else { return }
        
        self.countryCodeLabel.text = code
        self.countryName.text = name
        
        let img = "flag_\(shortName.lowercased())"
        self.countryFlag.image = UIImage(named: img)
    }
}

