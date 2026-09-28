/*
 * Reactions
 */

import UIKit

/**
 A `ReactionButton` object is a control that executes a reaction in response to user interactions.

 You can tap a reaction button in order to highlight/unhighlight a reaction. You can also make a long press to the button to display a `ReactionSelector` if you have attached one.
 
 You can configure/skin the button using a `ReactionButtonConfig`.
 */

protocol ReactionsSelectionDelegate:AnyObject {
    func selectedReactions(name:String,isButtonTapped:Bool,reaction:Reaction)
}


public final class ReactionButton: UIReactionControl {
  weak var reactionDelegate:ReactionsSelectionDelegate?
  var isforCommentDetails = false
  private let iconImageView: UIImageView = Components.reactionButton.facebookLikeIcon()
  private let titleLabel: UILabel        = Components.reactionButton.facebookLikeLabel()
  private lazy var overlay: UIView       = UIView().build {
    $0.clipsToBounds   = false
    $0.backgroundColor = .clear
    $0.alpha           = 0
    $0.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(ReactionButton.dismissReactionSelector)))
  }

    var isIconHidden: Bool = true

  /**
   A Boolean value indicating whether the reaction button is in the selected state.
   */
  public override var isSelected: Bool {
    didSet { update() }
  }

  /**
   The reaction button configuration.
   */
  public var config: ReactionButtonConfig = ReactionButtonConfig() {
    didSet { update() }
  }

  /**
   The reaction used to build the button.
   
   The reaction `title` fills the button one, and the `alternativeIcon` is used to display the icon. If the `alternativeIcon` is nil, the `icon` is used instead.
   */
  public var reaction = Reaction.facebook.like {
    didSet { update() }
  }

  /**
   The attached selector that the button will use in order to choose a reaction.
   
   There are two ways to display the selector: calling the `presentReactionSelector` method or by doing a long press to the button.
   */
  public var reactionSelector: ReactionSelector? {
    didSet { setupReactionSelect(old: oldValue) }
  }

  // MARK: - Building Object

  override func setup() {
    addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(ReactionButton.tapAction)))
    addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(ReactionButton.longPressAction)))

    addSubview(iconImageView)
    addSubview(titleLabel)
  }

  private func setupReactionSelect(old: ReactionSelector?) {
    if let selector = reactionSelector {
      overlay.addSubview(selector)
    }

    old?.removeFromSuperview()
    old?.removeTarget(self, action: #selector(ReactionButton.reactionSelectorTouchedUpInsideAction), for: .touchUpInside)
    old?.removeTarget(self, action: #selector(ReactionButton.reactionSelectorTouchedUpOutsideAction), for: .touchUpOutside)

    reaction = reactionSelector?.reactions.first ?? Reaction.facebook.like

    reactionSelector?.addTarget(self, action: #selector(ReactionButton.reactionSelectorTouchedUpInsideAction), for: .touchUpInside)
    reactionSelector?.addTarget(self, action: #selector(ReactionButton.reactionSelectorTouchedUpOutsideAction), for: .touchUpOutside)
  }

  // MARK: - Updating Object State

  override func update() {
      if isSelected{
          iconImageView.image = isforCommentDetails ? nil : reaction.icon
          titleLabel.text     = reaction.title
      }else{
          iconImageView.image = isforCommentDetails ? nil :AppImages.firstLike.withRenderingMode(.alwaysTemplate)
          titleLabel.text     = "Like"
      }
    titleLabel.font     = config.font

    let iconSize   = min(bounds.width - config.spacing, bounds.height) - config.iconMarging * 2
    let titleSize  = titleLabel.sizeThatFits(CGSize(width: bounds.width - iconSize, height: bounds.height))
    var iconFrame  = CGRect(x: 0, y: (bounds.height - iconSize) / 2, width: iconSize, height: iconSize)
    var titleFrame = CGRect(x: iconSize + config.spacing, y: 0, width: titleSize.width, height: bounds.height)

    if config.alignment == .right {
      iconFrame.origin.x  = bounds.width - iconSize
      titleFrame.origin.x = bounds.width - iconSize - config.spacing - titleSize.width
    }
    else if config.alignment == .centerLeft || config.alignment == .centerRight {
      let emptyWidth = bounds.width - iconFrame.width - titleLabel.bounds.width - config.spacing

      if config.alignment == .centerLeft {
        iconFrame.origin.x  = emptyWidth / 2
        titleFrame.origin.x = emptyWidth / 2 + iconSize + config.spacing
      }
      else {
        iconFrame.origin.x  = emptyWidth / 2 + titleSize.width + config.spacing
        titleFrame.origin.x = emptyWidth / 2
      }
    }

    iconImageView.frame = iconFrame
    titleLabel.frame    = titleFrame
    UIView.transition(with: titleLabel, duration: 0.15, options: .transitionCrossDissolve, animations: { [unowned self] in
      self.iconImageView.tintColor = self.isSelected ? self.reaction.color : self.config.neutralTintColor
      self.titleLabel.textColor    = self.isSelected ? self.reaction.color : self.config.neutralTintColor
      }, completion: nil)
      reactionDelegate?.selectedReactions(name: reaction.title, isButtonTapped: self.isSelected,reaction: reaction)
  }

  // MARK: - Responding to Gesture Events

  @objc func tapAction(_ gestureRecognizer: UITapGestureRecognizer) {
      if UserModel.main.firstName.isBlank{
          AppDelegate.shared.window?.rootViewController?.showAlert(title: "Name & Email Required",
                                                                   msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
              return
          }
          return
      }
    isSelected = !isSelected

    if isSelected {
      UIView.animateKeyframes(withDuration: 0.3, delay: 0, options: .calculationModeCubic, animations: { [weak self] in
        UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5, animations: {
          self?.iconImageView.transform = CGAffineTransform(scaleX: 1.8, y: 1.8)
        })
        UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5, animations: {
          self?.iconImageView.transform = .identity
        })
        }, completion: nil)
    }

    sendActions(for: .touchUpInside)
  }

  private var isLongPressMoved = false

  @objc func longPressAction(_ gestureRecognizer: UILongPressGestureRecognizer) {
      if UserModel.main.firstName.isBlank{
          AppDelegate.shared.window?.rootViewController?.showAlert(title: "Name & Email Required",
                                                                   msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
              return
          }
          return
      }
    guard let selector = reactionSelector, selector.reactions.count > 1 else { return }

    if gestureRecognizer.state == .began {
      isLongPressMoved = false

      displayReactionSelector(feedback: .slideFingerAcross)
    }

    if gestureRecognizer.state == .changed {
      isLongPressMoved = true

      selector.longPressAction(gestureRecognizer)
    }
    else if gestureRecognizer.state == .ended {
      if isLongPressMoved {
        selector.longPressAction(gestureRecognizer)

        dismissReactionSelector()
      }
      else {
        selector.feedback = .tapToSelectAReaction
      }
    }
  }

  // MARK: - Responding to Select Events

  @objc func reactionSelectorTouchedUpInsideAction(_ sender: ReactionSelector) {
    guard let selectedReaction = sender.selectedReaction else { return }

    let isReactionChanged = reaction != selectedReaction || !isSelected

    reaction   = selectedReaction
    isSelected = true

    if isReactionChanged {
      sendActions(for: .valueChanged)
    }

    dismissReactionSelector()
  }

  @objc func reactionSelectorTouchedUpOutsideAction(_ sender: ReactionSelector) {
    dismissReactionSelector()
  }

  // MARK: - Presenting Reaction Selectors

  /**
   Presents the attached reaction selector.
   
   If no reaction selector is attached, the method does nothing.
   */
  public func presentReactionSelector() {
    displayReactionSelector(feedback: .tapToSelectAReaction)
  }

  /**
   Dismisses the attached reaction selector that was presented by the button.
   */
  @objc public func dismissReactionSelector() {
    reactionSelector?.feedback = nil

    animateOverlay(alpha: 0, center: CGPoint(x: overlay.bounds.midX, y: overlay.bounds.midY))
  }

  private func displayReactionSelector(feedback: ReactionFeedback) {
    guard let selector = reactionSelector, let window = UIApplication.shared.keyWindow, selector.reactions.count > 1 else { return }

    if overlay.superview == nil {
      UIApplication.shared.keyWindow?.addSubview(overlay)
    }

    overlay.frame = CGRect(x:0 , y: 0, width: window.bounds.width, height: window.bounds.height * 2)

    let centerPoint = convert(CGPoint(x: bounds.midX, y: 0), to: nil)
    selector.frame  = selector.boundsToFit()

    switch config.alignment {
    case .left:
      selector.center = CGPoint(x: centerPoint.x + (selector.bounds.width - bounds.width) / 2, y: centerPoint.y)
    case .right:
      selector.center = CGPoint(x: centerPoint.x - (selector.bounds.width - bounds.width) / 2, y: centerPoint.y)
    case .center:
        selector.center = CGPoint(x: centerPoint.x  + (selector.bounds.width - bounds.width) / 2, y: centerPoint.y)
    case .commentCenter:
        if UIDevice.width >= 410{
            selector.center = CGPoint(x: 210 , y: centerPoint.y)
        }else if UIDevice.width >= 370{
            selector.center = CGPoint(x: 193 , y: centerPoint.y)
        }
    default:
      selector.center = centerPoint
    }

    if selector.frame.origin.x - config.spacing < 0 {
      selector.center = CGPoint(x: selector.center.x - selector.frame.origin.x + config.spacing, y: centerPoint.y)
    }
    else if selector.frame.origin.x + selector.frame.width + config.spacing > overlay.bounds.width {
      selector.center = CGPoint(x: selector.center.x - (selector.frame.origin.x + selector.frame.width + config.spacing - overlay.bounds.width), y: centerPoint.y)
    }

    selector.feedback = feedback

    animateOverlay(alpha: 1, center: CGPoint(x: overlay.bounds.midX, y: overlay.bounds.midY - selector.bounds.height))
  }

  private func animateOverlay(alpha: CGFloat, center: CGPoint) {
    UIView.animate(withDuration: 0.1) { [weak self] in
      guard let overlay = self?.overlay else { return }
      
      overlay.alpha  = alpha
      overlay.center = center
    }
  }
}
