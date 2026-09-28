//
//  NotificationListVC.swift
//  Puur
//
//  Created by Admin on 09/02/21.
//

import UIKit

class NotificationListVC: BaseVC {

    //MARK:- IBOUTLETS ====================================================================
    @IBOutlet private weak var notificationTableView: UITableView!

    
    //MARK:- Private Variables ============================================================
    private lazy var refreshControl: UIRefreshControl = {
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(handleRefresh(_:)), for: .valueChanged)
        return refreshControl
    }()
    
    /// Used to set empty data on backView of TableView
    private lazy var emptyDataLabel: UILabel = {
        let label = UILabel(frame: notificationTableView.bounds)
        label.textAlignment = .center
        label.font = AppFonts.SourceSansProSemiBold.withSize(17)
        label.textColor = AppColors.navTitleColor.withAlphaComponent(0.35)
        return label
    }()
    /// Controller Object
    var controller: NotificationListController = NotificationListController()
    
    //MARK:- View Life Cycle =====================================================
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        initialSetups()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = true
        self.navigationController?.setNavigationBarHidden(false, animated: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }

}

//MARK:- Private functions ======================================================
extension NotificationListVC {
    
    /// Initial Setups
    private func initialSetups() {
        setNavigationBar(title: LocalizedString.notifications.localized)
        setupTableView()
        
        controller.delegate = self
        controller.getNotificationList()
    }
    
    private func setupTableView() {
        notificationTableView.tableFooterView = UIView()
        notificationTableView.registerCell(with: NotificationListTVCell.self)
        notificationTableView.delegate = self
        notificationTableView.dataSource = self
        
        notificationTableView.refreshControl = self.refreshControl
    }
    
    /// Handles pull to refresh
    /// - Parameter refreshControl: 
    @objc private func handleRefresh(_ refreshControl: UIRefreshControl) {
        controller.handleRefresh()
        refreshControl.endRefreshing()
    }
    
    private func moveToCalendar(invitationDate:String) {
        if self.tabBarController?.selectedIndex == 2 {
            self.navigationController?.popToRootViewController(animated: true)
            if let rootVC = self.tabBarController?.viewControllers?[2] as? UINavigationController{
                let vc = rootVC.children.last
                if vc is CalendarVC {
                    if let root = vc as? CalendarVC {
                        root.showAndRefreshDataForDate(date: invitationDate.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) ?? Date())
                    }
                }
            }
        }
        else {
            AppUserDefaults.save(value: invitationDate,
                                 forKey: .bookDate)
            AppUserDefaults.save(value: true, forKey: .isbookScreen)
            self.tabBarController?.selectedIndex = 2
        }
    }
    
}

//MARK:- NotificationListDelegate ======================================================
extension NotificationListVC: NotificationListDelegate {

    func listSuccess() {
        notificationTableView.reloadData()
    }
    
    func listFailure() {
        notificationTableView.reloadData()
    }
    
    func setEmptyDataSet(title: String) {
        emptyDataLabel.text = title
        notificationTableView.backgroundView = emptyDataLabel
    }
    
    func removeBackView() {
        notificationTableView.backgroundView = nil
    }
    
    func reloadRow(at indexPath: IndexPath) {
        notificationTableView.reloadRows(at: [indexPath], with: .fade)
    }
    
    func gotoCalendar(startTime:String){
        moveToCalendar(invitationDate: startTime)
    }
    
}
