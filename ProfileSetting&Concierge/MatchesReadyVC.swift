//
//  MatchesReadyVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit

class MatchesReadyVC: BaseVC {

    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var matchesTableView: UITableView!
    @IBOutlet weak var doneButton: UIButton!
    @IBOutlet weak var doneButtonView: UIView!
    
    //MARK:- View Life Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
}

//MARK:- Private Functions
//==========================
extension MatchesReadyVC {
    private func initialSetup() {
        setupFont()
        setupColors()
        setupTableView()
    }
    
    private func setupFont() {
        doneButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    private func setupColors() {
        doneButton.backgroundColor = AppColors.rgb35_31_32
        doneButton.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
    }
    
    private func setupTableView() {
//        matchesTableView.contentInset = UIEdgeInsets(top: 0, left: 24, bottom: 0, right: 24)
        matchesTableView.dataSource = self
        matchesTableView.delegate = self
        matchesTableView.registerCell(with: CalendarCell.self)
    }
}

extension MatchesReadyVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: CalendarCell.self)
        cell.backgroundColor = AppColors.clear
        if (indexPath.row) == 2 {
            cell.setupBlackColors(button1: cell.acceptButton, button2: cell.editButton, button3: cell.declineButton)
        } else {
            cell.setupRedColors(button1: cell.acceptButton, button2: cell.editButton, button3: cell.declineButton)
        }
        return cell
    }
}


