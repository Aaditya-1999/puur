/*
 * Reactions
 */

import UIKit

/// Default implementation of the facebook reactions.
extension Reaction {
  /// Struct which defines the standard facebook reactions.
    public struct facebook {
        /// The facebook's "like" reaction.
        public static var like: Reaction {
            return reactionWithId("thumpsup")
        }
        
        /// The facebook's "love" reaction.
        public static var love: Reaction {
            return reactionWithId("like")
        }
        
        /// The facebook's "haha" reaction.
        public static var care: Reaction {
            return reactionWithId("care")
        }
        /// The facebook's "haha" reaction.
        public static var haha: Reaction {
            return reactionWithId("haha")
        }
        
        /// The facebook's "wow" reaction.
        public static var wow: Reaction {
            return reactionWithId("wow")
        }
        
        /// The facebook's "sad" reaction.
        public static var sad: Reaction {
            return reactionWithId("sad")
        }
        
        /// The facebook's "angry" reaction.
        public static var angry: Reaction {
            return reactionWithId("angry")
        }
        
        /// The list of standard facebook reactions in this order: `.like`, `.love`, `.haha`, `.wow`, `.sad`, `.angry`.
        public static let all: [Reaction] = [facebook.like, facebook.love, facebook.care, facebook.haha, facebook.wow, facebook.sad, facebook.angry]
        
        // MARK: - Convenience Methods
        
        private static func reactionWithId(_ id: String) -> Reaction {
            var color: UIColor = .black
            var alternativeIcon: UIImage? = nil
            var idd = id
            switch id {
            case "thumpsup":
                color   = AppColors.rgb66_131_255
                idd = "Like"
                alternativeIcon = AppImages.firstLike.withRenderingMode(.alwaysTemplate)
                return Reaction(id: id, title: idd.localized(from: "FacebookReactionLocalizable"),
                                color: color,
                                icon: imageWithName("thumpsup"),
                                alternativeIcon: alternativeIcon)
                
            case "love", "like":
                idd = "Love"
                color = UIColor(red: 0.93, green: 0.23, blue: 0.33, alpha: 1)
                return Reaction(id: id, title: idd.localized(from: "FacebookReactionLocalizable"),
                                color: color,
                                icon: imageWithName("like"),
                                alternativeIcon: alternativeIcon)
                
            case "angry":
                color = UIColor(red: 0.96, green: 0.37, blue: 0.34, alpha: 1)
                return Reaction(id: id, title: id.localized(from: "FacebookReactionLocalizable"),
                                color: color,
                                icon: imageWithName(id),
                                alternativeIcon: alternativeIcon)
                
            default:
                color = AppColors.starYello
                return Reaction(id: id, title: id.localized(from: "FacebookReactionLocalizable"),
                                color: color,
                                icon: imageWithName(id),
                                alternativeIcon: alternativeIcon)
            }
        }
        
        private static func imageWithName(_ name: String) -> UIImage {
            let jeremyGif = UIImage.gifImageWithName(name: name)
            return jeremyGif ?? AppImages.firstLike
        }
    }
}

