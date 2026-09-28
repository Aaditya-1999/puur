//
//  ReactionTVCellVM.swift
//  Puur
//
//  Created by appinventiv on 08/06/23.
//

import Foundation


enum FriendShipStatus: Comparable {
    case invite, invited, puurPal, blocked(_ val: String), none
}

class ReactionTVCellVM {
    
    var userImage: String?
    var firstName: String?
    var lastName: String?
    var userName: String?
    var userID: String
    var commentType: String?
    var eircaPoints: Int = 0
    var rating: String = ""
    var palCount: Int = 0
    var isPermimumUser = false
    var isInvited: Bool = false
    var friendShipStatus: FriendShipStatus = .invite
    
    init(model: PostReactionListModel) {
        self.userImage = model.profilePicture
        self.firstName = model.firstName
        self.lastName = model.lastName
        self.userName = (self.firstName ?? "") + " " + (self.lastName ?? "")
        self.userID   = model.uid
        self.commentType = model.type ?? ""
        self.eircaPoints = model.eircaPoints ?? 0
        self.rating = String(format: "%.1f", model.rating ?? 0)
        self.palCount = model.palCount ?? 0
        self.isInvited = model.isInvited ?? false
        self.isPermimumUser = model.isSubscription ?? false
   
        if model.isPuurPal == true {
            self.friendShipStatus = model.isPuurPal == true ? .puurPal : .invite
        }else {
            self.friendShipStatus = model.isInvited == true ? .invited : .invite
        }
    }
    
}
