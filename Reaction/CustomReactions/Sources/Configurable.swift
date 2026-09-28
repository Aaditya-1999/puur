/*
 * Reactions
*/

import Foundation

/// Protocol to create a config object.
protocol Configurable {
  /**
   The builder block.
   The block gives a reference of receiver you can configure.
   */
  typealias ConfigurableBlock = (Self) -> Void

  /**
   Initialize a configurable with default values.

   - Parameter block: A configurable block to configure itself.
   */
  init(block: ConfigurableBlock)
}
