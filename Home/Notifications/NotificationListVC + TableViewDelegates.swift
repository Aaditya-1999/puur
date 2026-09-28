//
//  NotificationListVC + TableViewDelegates.swift
//  Puur
//
//  Created by Admin on 09/02/21.
//

import UIKit

//MARK:- UITableViewDelegate, UITableViewDataSource  ==========================================
extension NotificationListVC: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        controller.data.notificationList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: NotificationListTVCell.self, indexPath: indexPath)
        cell.populateData(data: controller.data.notificationList[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if controller.data.nextHit > 1, indexPath.row == (controller.data.notificationList.count - 1)  {
            controller.getNotificationList()
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        controller.didSelect(indexPath: indexPath,vc: self)
    }
    
}
