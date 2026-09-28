/*
 * Reactions
 */

/**
 The delegate of a `ReactionSelector` object should adopt the `ReactionFeedbackDelegate` protocol. It allows the delegate to know in which state the selector is.
 */
public protocol ReactionFeedbackDelegate: AnyObject {
  /**
   Tells the delegate that the feedback did changed.

   - Parameter feedback: The reaction feedback.
   */
  func reactionFeedbackDidChanged(_ feedback: ReactionFeedback?)
}
