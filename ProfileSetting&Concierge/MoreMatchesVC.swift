//
//  MoreMatchesVC.swift
//  Puur
//
//  Created by Admin on 08/02/21.
//

import UIKit

class MoreMatchesVC: BaseVC {
    
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var matchesTableView: UITableView!
    @IBOutlet weak var headingLabel: UILabel!
    
    //MARK:- PROPERTIES
    //================
    var count: Int?
    
    //MARK:- VIEW CYCLE
    //================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setupData()
    }
    
    //MARK:- PRIVATE FUNCTION
    //======================
    private func initialSetup() {
        matchesTableView.delegate = self
        matchesTableView.dataSource = self
        matchesTableView.registerCell(with: ConciergeCell.self)
        
    }
    
    private func setupData() {
        if count ?? 0 > 3 {
            headingLabel.text = LocalizedString.newUserRating4.localized
        }else{
            headingLabel.text = LocalizedString.newUserRatingless4.localized
        }
    }
    
    @IBAction func prefrencesTapped(_ sender: UIButton) {
        if UserModel.main.isProfileSetting2Complete {
            let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            self.navigationController?.pushViewController(vc, animated: true)
        }else {
            let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func laterBtnTapped(_ sender: UIButton) {
        AppDelegate.shared.makeRootToTabBarVC()
    }
    
}

extension MoreMatchesVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: ConciergeCell.self)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
