//
//  PostImageVideoCollectionView swift
//  Puur
//
//  Created by Rhytam Gulati on 27/11/20.
//

import UIKit

class PostImageVideoCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var stackHolderView: UIView!
    @IBOutlet weak var postImageView: UIImageView!
    @IBOutlet weak var playerView: AGVideoPlayerView!
    @IBOutlet weak var videoPlayButton: UIButton!
    
    var postDetail:PostMedia!
    var viewWidth:CGFloat!
    var playvideo:(()->Void)?
    var playerBtnTap:Bool = false
    var isAdminPosts:Bool = false

    
    override func awakeFromNib() {
        super.awakeFromNib()
        postImageView.image = nil//AppImages.postPlaceHolder
        videoPlayButton.isHidden = true
        postImageView.isUserInteractionEnabled = true
        
        let imageLongPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPressImage(_:)))
        postImageView.addGestureRecognizer(imageLongPressGesture)

    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        postImageView.image = nil
        playerView?.playerController.player?.pause()
        playerView?.playerController.player = nil
        playerView?.videoUrl = nil
    }
    
    @IBAction func videoPlayTapped(_ sender: UIButton) {
        videoPlayButton.isHidden = false
        guard let playvideo = playvideo else { return  }
        playvideo()
    }
    
    func populateCellForAdmin(media:PostMedia,isAdminPost:Bool=false){
        videoPlayButton.isHidden = true
        if media.mediaType == ApiKey.video {
            guard let url = URL(string: media.url ?? "") else {return}
            stackHolderView.isHidden = true
            if playerView.videoUrl != url {
                playerView.videoUrl = url
            }
            playerView.previewImageUrl = (media.thumb ?? "")
            playerView.shouldAutoplay = false
            playerView.shouldAutoRepeat = false
            playerView.showsCustomControls = false
            playerView.shouldSwitchToFullscreen = true
            playerView.shouldaspectFill = true
            if !playerBtnTap{
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    guard let _self = self else { return }
                    _self.playerView.isHidden = false
                    _self.videoPlayButton.isHidden = false
                    _self.playerBtnTap = true
                }
            }else{
                videoPlayButton.isHidden = false
                playerView.isHidden = false

            }
            
        } else {
            videoPlayButton.isHidden = true
            stackHolderView.isHidden = false
            postImageView.isHidden = false
            postImageView.setImage_kf_loader(imageString: media.url ?? "", placeHolderImage: nil)
            playerView.isHidden = true
        }
    }
    
    func populateCell(media:PostMedia,isAdminPost:Bool=false){
        videoPlayButton.isHidden = true
        //playerView.backgroundColor = .clear
        postImageView.contentMode = .scaleAspectFill
        if media.mediaType == ApiKey.video {
            guard let url = URL(string: media.url ?? "") else {return} 
            stackHolderView.isHidden = true
            if playerView.videoUrl != url {
                playerView.videoUrl = url
            }
            playerView.previewImageUrl = (media.thumb ?? "")
            playerView.shouldAutoplay = false
            playerView.shouldAutoRepeat = false
            playerView.showsCustomControls = false
            playerView.shouldSwitchToFullscreen = true
            playerView.shouldaspectFill = false
            if !playerBtnTap{
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    guard let _self = self else { return }
                    _self.playerView.isHidden = false
                    _self.videoPlayButton.isHidden = false
                    _self.playerBtnTap = true
                }
            }else{
                videoPlayButton.isHidden = false
                playerView.isHidden = false

            }
            
        } else {
            videoPlayButton.isHidden = true
            stackHolderView.isHidden = false
            postImageView.isHidden = false
            postImageView.setImage_kf_loader(imageString: media.url ?? "", placeHolderImage: nil)
            playerView.isHidden = true
        }
    }
    
    @objc func handleLongPressImage(_ gesture: UILongPressGestureRecognizer) {
            if gesture.state == .began {
                // Handle image copy here
                if let image = postImageView.image {
                    UIPasteboard.general.image = image
                    //CommonFunctions.showToastWithMessage("Image copied")
                }
            }
        }
    
}
