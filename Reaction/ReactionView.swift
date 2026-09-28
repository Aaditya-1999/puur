//
//  ReactionView.swift
//  Puur
//
//  Created by Admin  on 09/06/23.
//

import Foundation
import UIKit

public protocol FacebookLikeReactionDelegate {
    func selectedReaction(reaction: Reactionss,index:Int)
}

public class ReactionView: UIView {
    
    var delegate: FacebookLikeReactionDelegate!
    var sourceView: UIView!
    var gestureView: UIView!
    var reactions: [Reactionss]!
    var isFromDetails:Bool=false
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.white
        layer.shadowColor = UIColor.gray.cgColor
        layer.shadowRadius = 5
        layer.shadowOpacity = 0.5
        layer.shadowOffset = CGSize(width: 0, height: 5)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public func initialize(delegate: AnyObject, reactionsArray: [Reactionss], sourceView: UIView, gestureView: UIView,tagOnView:Int,Height:CGFloat=33) {
        let iconHeight: CGFloat = Height
        let padding: CGFloat = 8
        self.reactions = reactionsArray
        self.sourceView = sourceView
        self.gestureView = gestureView
        self.gestureView.tag = tagOnView
        self.delegate = delegate as? FacebookLikeReactionDelegate
        
        var imgs: [UIImage] = []
        
        var arrangedSubviews: [UIView] = []
        
        for (index, reaction) in reactions.enumerated() {
            
            imgs.append(UIImage.gifImageWithName(name: reaction.imageName) ?? UIImage())            
            let jeremyGif = UIImage.gifImageWithName(name: reaction.imageName)
            let imageView = UIImageView(image: jeremyGif)
            
            
            let imgView = imageView//UIImageView(image: UIImage(named: reaction.imageName!)!)
            imgView.isUserInteractionEnabled = true
            imgView.frame = CGRect(x: 0, y: 0, width: iconHeight, height: iconHeight)
            imgView.layer.borderColor = UIColor.clear.cgColor
            imgView.layer.borderWidth = 0
            imgView.contentMode = .scaleAspectFit
            imgView.tag = index
            reactions[index].tag = index
            arrangedSubviews.append(imgView)
        }
        
        let stackView = UIStackView(arrangedSubviews: arrangedSubviews)
        stackView.distribution = .fillEqually
        stackView.spacing = padding
        stackView.layoutMargins = UIEdgeInsets(top: padding, left: padding, bottom: padding, right: padding)
        stackView.isLayoutMarginsRelativeArrangement = true
        
        let width = (CGFloat(imgs.count) * iconHeight) + (CGFloat(imgs.count+1) * padding)
        self.frame = CGRect(x: 0, y: 0, width: width, height: iconHeight + 2 * padding)
        layer.cornerRadius = frame.height/2
        addSubview(stackView)
        stackView.frame = frame
        gestureView.gestureRecognizers?.removeAll()
        resetIconContainer()
        if Height == 33.0{
            isFromDetails = false
        }else{
            isFromDetails = true
        }
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress))
        gestureView.addGestureRecognizer(longPressGesture)
    }
    
    
    @objc func handleLongPress(gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            sourceView.addSubview(self)
            showViewWithAnimation(at: gesture.location(in: sourceView), in: sourceView)
       
        case .changed:
            performHittestOnView(at: gesture.location(in: self))
        
        case .ended:
            removeViewWithAnimation(at: gesture.location(in: self))
            
        case .possible:
            printDebug("possibel")
            
        case .cancelled:
            printDebug("canelled")
        
        default:
            break
        }
    }
    
    public func showViewWithAnimation(at point: CGPoint, in view: UIView) {
        alpha = 0
        let centerX = view.frame.origin.x+30
        transform = CGAffineTransform(translationX: centerX, y: point.y)
        
        // Change Alpha to visible
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
            self.alpha = 1
            self.transform = CGAffineTransform(translationX: centerX, y: point.y - 60)
        }) { [weak self] (_) in
            guard let self else {return}
            let lbl = UILabel()
            lbl.frame = CGRect(x: 7.5, y: 1 , width: lbl.frame.width + 10, height: 15)
            lbl.textColor = .white
            lbl.text = ""
            lbl.font = AppFonts.SourceSansProRegular.withSize(14)
            var bgView = UIView()
            if self.isFromDetails{
                 bgView = UIView(frame: CGRect(x: 120, y: -35, width: lbl.frame.width + 15, height: lbl.frame.height + 5))
            }else{
                 bgView = UIView(frame: CGRect(x: 120, y: -55, width: lbl.frame.width + 15, height: lbl.frame.height + 5))
            }
            bgView.alpha = 0
            bgView.addSubview(lbl)
            bgView.backgroundColor = UIColor.lightGray
            bgView.layer.cornerRadius = bgView.frame.height / 2
            self.addSubview(bgView)
        }
    }
    
    public func performHittestOnView(at point: CGPoint) {
        let fixedYlocation = CGPoint(x: point.x, y: point.y > 15 ? (self.frame.height / 2)  : point.y)
        //CGPoint(x: point.x, y: self.frame.height/2)
        let hitTestview = hitTest(fixedYlocation, with: nil)
        
        if hitTestview is UIImageView {
            UIView.animate(withDuration: 0.3) {
                let stackView = self.subviews.first
                stackView?.subviews.forEach({ (imgView) in
                    if  imgView != hitTestview{
                        imgView.transform = .identity
                    } else {
                        hitTestview?.transform = CGAffineTransform(scaleX: 1.55, y: 1.55).translatedBy(x: -0.25, y: -10)
                    }
                })
                
                
                let titles = self.reactions.map { (reaction) -> String in
                    return reaction.title!.capitalizedFirst
                }
                
                //Change positin of title
                for allViews in self.subviews{
                    for label in allViews.subviews  {
                        if let lbl = label as? UILabel {
                            lbl.tag = (hitTestview?.tag)!
                            if titles[(hitTestview?.tag)!] == "Thumpsup"{
                                lbl.text = "Like"
                            }else if titles[(hitTestview?.tag)!] == "Like"{
                                lbl.text = "Love"
                            }else{
                                lbl.text = titles[(hitTestview?.tag)!]
                            }
                            allViews.frame.size.width = label.frame.width + 15
                            allViews.center.x =  (point.x) //(hitTestview?.center.x)!
                            allViews.alpha = 1
                            lbl.sizeToFit()
                        }
                    }
                }
            }
        } else {
            UIView.animate(withDuration: 0.2) {
                let stackView = self.subviews.first
                stackView?.subviews.forEach({ (imgView) in
                    imgView.transform = .identity
                })
            }
            for vw in self.subviews{
                for lblView in  vw.subviews {
                    if lblView is UILabel {
                        vw.alpha = 0
                        break
                    }
                }
            }
        }
    }
    
    public func removeViewWithAnimation(at point: CGPoint) {
        
        let fixedYlocation = CGPoint(x: point.x, y: point.y > 15 ? (self.frame.height / 2)  : point.y)
        let hitTestview = self.hitTest(fixedYlocation, with: nil)
        if hitTestview is UIImageView {
            self.delegate.selectedReaction(reaction: self.reactions[hitTestview!.tag],index:gestureView.tag)
        }
        resetIconContainer()
    }
    
    private func resetIconContainer() {
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 1, initialSpringVelocity: 1, options: .curveEaseOut, animations: {
            let stackView = self.subviews.first
            stackView?.subviews.forEach({ (imgView) in
                imgView.transform = .identity
                self.transform = self.transform.translatedBy(x: 0, y: 20)
                self.alpha = 0
            })
        })  { (_) in
            for vw in self.subviews{
                for lblView in  vw.subviews {
                    if lblView is UILabel {
                        vw.removeFromSuperview()
                        break
                    }
                }
            }
            self.removeFromSuperview()
        }
    }
}

public class Reactionss {
    public var title:String!
    public var imageName:String!
    public var tag: Int?
    
    public init(title: String, imageName: String) {
        self.title = title
        self.imageName = imageName
    }
}
