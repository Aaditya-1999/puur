//
//  AppFonts.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit

enum AppFonts: String {
    case PlayfairDisplay_Black = "PlayfairDisplay-Black"
    case PlayfairDisplay_Bold = "PlayfairDisplay-Bold"
    case PlayfairDisplay_BlackItalic = "PlayfairDisplay-BlackItalic"
    case PlayfairDisplay_BoldItalic = "PlayfairDisplay-BoldItalic"
    case PlayfairDisplay_ExtraBold = "PlayfairDisplay-ExtraBold"
    case PlayfairDisplay_ExtraBoldItalic = "PlayfairDisplay-ExtraBoldItalic"
    case PlayfairDisplay_Italic = "PlayfairDisplay-Italic"
    case PlayfairDisplay_Medium = "PlayfairDisplay-Medium"
    case PlayfairDisplay_MediumItalic = "PlayfairDisplay-MediumItalic"
    case PlayfairDisplay_Regular = "PlayfairDisplay-Regular"
    case PlayfairDisplay_SemiBold = "PlayfairDisplay-SemiBold"
    case PlayfairDisplay_SemiBoldItalic = "PlayfairDisplay-SemiBoldItalic"
    case PlayfairDisplay_Italic_VariableFont_wght = "PlayfairDisplay-Italic-VariableFont_wght"
    case PlayfairDisplay_VariableFont_wght = "PlayfairDisplay-VariableFont_wght"
    case CaslonRegular = "Caslon Regular"
    case CaslonBold = "CaslonBold"
    case BrandonText_Medium = "BrandonText-Medium"
    case BrandonText_Regular = "BrandonText-Regular"
    case BrandonText_Bold = "BrandonText-Bold"
    case BrandonText_Light = "BrandonText-Light"
    case SourceSansProBlack = "SourceSansPro-Black"
    case SourceSansProBlackItalic = "SourceSansPro-BlackItalic"
    case SourceSansProBold = "SourceSansPro-Bold"
    case SourceSansProBoldItalic = "SourceSansPro-BoldItalic"
    case SourceSansProExtraLight = "SourceSansPro-ExtraLight"
    case SourceSansProItalic = "SourceSansPro-Italic"
    case SourceSansProExtraLightItalic = "SourceSansPro-ExtraLightItalic"
    case SourceSansProLight = "SourceSansPro-Light"
    case SourceSansProLightItalic = "SourceSansPro-LightItalic"
    case SourceSansProRegular = "SourceSansPro-Regular"
    case SourceSansProSemiBold = "SourceSansPro-SemiBold"
    case SourceSansProSemiBoldItalic = "SourceSansPro-SemiBoldItalic"
    
}

extension AppFonts {
    func withSize(_ fontSize: CGFloat) -> UIFont {
        let font  =  UIFont(name: self.rawValue, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
        return UIFontMetrics.default.scaledFont(for: font)

        //        return UIFont(name: self.rawValue, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
    }

    func withDefaultSize() -> UIFont {
        return UIFont(name: self.rawValue, size: 15.0) ?? UIFont.systemFont(ofSize: 15.0)
    }
    
    func withFixedSize() -> UIFont {
        return UIFont(name: self.rawValue, size: 18.0) ?? UIFont.systemFont(ofSize: 18.0)
    }
    
    func withFixedSizeTwenty() -> UIFont {
        return UIFont(name: self.rawValue, size: 20) ?? UIFont.systemFont(ofSize: 20)
    }
    
    func withFixedLargeSize(_ fontSize: CGFloat) -> UIFont {
       // let font  =  UIFont(name: self.rawValue, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
        return UIFont(name: self.rawValue, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
    }

}
//    .withSize(max(scaledFont.pointSize, minFontSize))
