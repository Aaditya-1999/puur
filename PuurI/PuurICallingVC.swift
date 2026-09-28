//
//  PuurICallingVC.swift
//  Puur
//
//  Created by Admin on 23/09/25.
//

import UIKit

class PuurICallingVC: UIViewController {
    
    //MARK:- OUTLETS
    //==============
    @IBOutlet weak var backgroundImage: UIImageView!
    @IBOutlet weak var EmmaNameLabel: UILabel!
    @IBOutlet weak var emmaImage: UIImageView!
    @IBOutlet weak var muteButton: UIButton!
    @IBOutlet weak var speakerButotn: UIButton!
    @IBOutlet weak var ringingLabel: UILabel!
    
    //MARK:- Properties
    var isFromNowButtonTapped:Bool = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        muteButton.imageView?.contentMode = .scaleToFill
        speakerButotn.imageView?.contentMode = .scaleToFill
        backgroundImage.setImage_kf(imageString: "https://video.puur.com/1754997601613.png", placeHolderImage: nil)
        emmaImage.setImage_kf(imageString: "https://video.puur.com/1754997601613.png", placeHolderImage: nil)
        EmmaNameLabel.text = "Emma"
     
        
        EmmaNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(24)
        ringingLabel.font = AppFonts.SourceSansProSemiBold.withSize(18)
        
            AppDelegate.shared.callManagers.startCall(handle: "Emma")
            gotoCall()
    }
    
    private func gotoCall(){
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            let vc = PuurIVideoPlayer.instantiate(fromAppStoryboard: .PuurI)
            vc.isFromNowButtonTapped = true
            self.navigationController?.pushViewController(vc, animated: true)
            
        }
    }
}
