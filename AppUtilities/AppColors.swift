//
//  AppColors.swift
//  Epluribus
//
//  Created by Epluribus on 20/04/17.
//  Copyright © 2017 MOXY. All rights reserved.
//

import Foundation
import UIKit

class AppColors: UIColor {
    static var appBasicBG       : UIColor { getColor("AppBasicBG") }
    static var rgb49_50_53      : UIColor { getColor("rgb49_50_53") }
    static var rgb35_31_32      : UIColor { getColor("rgb35_31_32") }
    static var pureWhite        : UIColor { getColor("PureWhite") }
    static var pureBlack        : UIColor { getColor("PureBlack") }
    static var rgb93_93_93_22   : UIColor { getColor("rgb93_93_93_22") }
    static var rgb232_228_231   : UIColor { getColor("rgb232_228_231") }
    static var black25Shadow    : UIColor { getColor("Black0.25") }

    static var navTitleColor    : UIColor { return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 1) } // rgb 35 31 32

    static var BeginDisabled    : UIColor { return #colorLiteral(red: 0.5960784314, green: 0.6, blue: 0.6078431373, alpha: 1) } // rgb 51 51 51

    static var textfieldText    : UIColor { return #colorLiteral(red: 0.2705882353, green: 0.2705882353, blue: 0.2705882353, alpha: 1) } // rgb 51 51 51
    static var textfieldBorder  : UIColor { return #colorLiteral(red: 0.6000000238, green: 0.6000000238, blue: 0.6000000238, alpha: 1) } // rgb 153 153 153
    static var loaderColor      : UIColor { return #colorLiteral(red: 0.3176470588, green: 0.5803921569, blue: 0.4588235294, alpha: 1) } // rgb 81 148 117
    static var loaderBkgroundColor: UIColor { return #colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.145708476) } // rgb 0 0 0 alpha 0.5
    static var whiteLoaderBkgroundColor: UIColor { return #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1) } // rgb 255 255 255
    static var validationColor  : UIColor { return #colorLiteral(red: 0.003921568627, green: 0.6431372549, blue: 0.8039215686, alpha: 1) }


    // MARK: Prelogin Colors
    //=================================
    static var darkThemeColor   : UIColor { return #colorLiteral(red: 1, green: 0.4159099758, blue: 0.7092826962, alpha: 1) } // rgb 255 106 181
    static var themeColor       : UIColor { return #colorLiteral(red: 0.9764705882, green: 0.9568627451, blue: 0.9450980392, alpha: 1) } // rgb 249 244 241
    static var darkSlateBlue    : UIColor { return #colorLiteral(red: 0.09411764706, green: 0.1843137255, blue: 0.3176470588, alpha: 1) } // rgb 24 47 81
    static var cloudyBlue       : UIColor { return #colorLiteral(red: 0.7294117647, green: 0.7411764706, blue: 0.7803921569, alpha: 1) } // rgb 186 189 199
    static var veryLightPink    : UIColor { return #colorLiteral(red: 0.8352941176, green: 0.8352941176, blue: 0.8352941176, alpha: 1) } // rgb 213 213 213
    static var themeSeparator   : UIColor { return #colorLiteral(red: 0.6078431373, green: 0.6078431373, blue: 0.6078431373, alpha: 1) } // rgb 155 155 155
    static var alertRed         : UIColor { return #colorLiteral(red: 1, green: 0, blue: 0, alpha: 1) } // rgb 215 218 225
    static var greyishBrown     : UIColor { return #colorLiteral(red: 0.2901960784, green: 0.2901960784, blue: 0.2901960784, alpha: 1) }//rgb 74 74 74
    static var paleGrey         : UIColor { return #colorLiteral(red: 0.968627451, green: 0.968627451, blue: 0.9764705882, alpha: 1) }//rgb 247 247 249
    static var robinSEgg        : UIColor { return #colorLiteral(red: 0.4392156863, green: 0.8705882353, blue: 0.9921568627, alpha: 1) }//rgb 112 222 253
    static var brightCyan       : UIColor { return #colorLiteral(red: 0.3333333333, green: 0.8156862745, blue: 0.9490196078, alpha: 1) }//rgb 85 208 242
    static var lightRedColor    : UIColor { return #colorLiteral(red: 0.7529411765, green: 0.2666666667, blue: 0.2549019608, alpha: 0.05) }//rgb 192 68 65
    static var textColor        : UIColor { return #colorLiteral(red: 0.1647058824, green: 0.1647058824, blue: 0.1647058824, alpha: 1) } // rgb 42 42 42
    static var lightBlueGrey    : UIColor { return #colorLiteral(red: 0.8039215686, green: 0.8156862745, blue: 0.8431372549, alpha: 1) } // rgb 205 208 215
    static var darkBlueGrey     : UIColor { return #colorLiteral(red: 0.1803921569, green: 0.2901960784, blue: 0.4509803922, alpha: 1) } // rgb 46 74 115
    static var denimBlue        : UIColor { return #colorLiteral(red: 0.1960784314, green: 0.3333333333, blue: 0.6235294118, alpha: 1) } // rgb 58 85 159
    static var midBlue          : UIColor { return #colorLiteral(red: 0.1333333333, green: 0.368627451, blue: 0.7215686275, alpha: 1) } // rgb 58 85 159
    static var marine           : UIColor { return #colorLiteral(red: 0.03529411765, green: 0.1215686275, blue: 0.3450980392, alpha: 1) } // rgb 9 31 88
    static var darkSlateBlueTwo : UIColor { return #colorLiteral(red: 0.1215686275, green: 0.2156862745, blue: 0.3568627451, alpha: 1) } // rgb 31 55 91
    static var brownishGrey     : UIColor { return #colorLiteral(red: 0.4352941176, green: 0.4352941176, blue: 0.4352941176, alpha: 1) } // rgb 111 111 111
    static var greyWhite        : UIColor { return #colorLiteral(red: 0.937254902, green: 0.937254902, blue: 0.937254902, alpha: 1) } // rgb 239 239 239
    static var brownGrey        : UIColor { return #colorLiteral(red: 0.5411764706, green: 0.5411764706, blue: 0.5411764706, alpha: 1) } // rgb 138 138 138
    static var paleLilac        : UIColor { return #colorLiteral(red: 0.9254901961, green: 0.9254901961, blue: 0.9411764706, alpha: 1) } // rgb 236 236 240
    static var battleshipGrey   : UIColor { return #colorLiteral(red: 0.4274509804, green: 0.4392156863, blue: 0.4745098039, alpha: 1) } // rgb 109 112 121
    
    static var semiDarkThemeColor   : UIColor { return #colorLiteral(red: 1, green: 0.8274509804, blue: 0.9137254902, alpha: 1) } // rgb 255 211 233
    static var bluishBorderColor    : UIColor { return #colorLiteral(red: 0.1215686275, green: 0.2156862745, blue: 0.3568627451, alpha: 0.4530149648) }//rgb 31 55 91
    static var lightBlueGreyThree   : UIColor { return #colorLiteral(red: 0.7647058824, green: 0.7725490196, blue: 0.7960784314, alpha: 1) } // rgb 195 197 203
    static var lightBlueGreyFour    : UIColor { return #colorLiteral(red: 0.7411764706, green: 0.7882352941, blue: 0.8588235294, alpha: 1) } // rgb 189 201 219


    // MARK: Postlogin Colors
    //=================================
    static var powderBlue       : UIColor { return #colorLiteral(red: 0.8235294118, green: 0.8431372549, blue: 0.8705882353, alpha: 0.2045475072) } // rgb 210 215 222
    static var powderBlueTwo    : UIColor { return #colorLiteral(red: 0.6980392157, green: 0.8078431373, blue: 0.9647058824, alpha: 1) } // rgb 178 206 246
    static var blackThree       : UIColor { return #colorLiteral(red: 0.06666666667, green: 0.06666666667, blue: 0.06666666667, alpha: 1) } // rgb 17 17 17
    static var blackFive        : UIColor { return #colorLiteral(red: 0.1019607843, green: 0.1019607843, blue: 0.1019607843, alpha: 1) } // rgb 26 26 26
    static var paleGreyTwo      : UIColor { return #colorLiteral(red: 0.9568627451, green: 0.9607843137, blue: 0.9647058824, alpha: 1) }//rgb 244 245 246
    static var paleGreyThree    : UIColor { return #colorLiteral(red: 0.968627451, green: 0.9725490196, blue: 0.9803921569, alpha: 1) }//rgb 247 248 250
    static var blueyGrey        : UIColor { return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 1) } // rgb 160 162 166
    static var paleGreyFour     : UIColor { return #colorLiteral(red: 0.9411764706, green: 0.9529411765, blue: 0.9647058824, alpha: 1) }//rgb 240 243 246
    static var lightGreyBlue    : UIColor { return #colorLiteral(red: 0.6745098039, green: 0.6784313725, blue: 0.7058823529, alpha: 1) } // rgb 172 173 180
    static var paleGreySix      : UIColor { return #colorLiteral(red: 0.9529411765, green: 0.9568627451, blue: 0.968627451, alpha: 1) } // rgb 243 244 247
    static var brownishGreyTwo  : UIColor { return #colorLiteral(red: 0.4156862745, green: 0.4156862745, blue: 0.4156862745, alpha: 1) } // rgb 106 106 106
    static var lightBlueGreyTwo : UIColor { return #colorLiteral(red: 0.8156862745, green: 0.8274509804, blue: 0.8549019608, alpha: 1) } // rgb 208 211 218
    static var silver           : UIColor { return #colorLiteral(red: 0.7294117647, green: 0.7411764706, blue: 0.7803921569, alpha: 1) } // rgb 186 189 199
    static var algaeGreen       : UIColor { return #colorLiteral(red: 0.1450980392, green: 0.7254901961, blue: 0.431372549, alpha: 1) } // rgb 37 185 110
    static var paleGreyEight    : UIColor { return #colorLiteral(red: 0.9333333333, green: 0.937254902, blue: 0.9490196078, alpha: 1) } // rgb 238 239 242
    static var shimmerColor     : UIColor { return #colorLiteral(red: 0.9292069116, green: 0.9373014758, blue: 0.9615851684, alpha: 1) } // rgb 208 211 218
    static var placeholderColor : UIColor { return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.5) } // rgb 35, 31, 32
    static var coralPink        : UIColor {return #colorLiteral(red: 1, green: 0.4117647059, blue: 0.4705882353, alpha: 1)} // rgb 255, 105, 120
    static var rgb197_197_197   : UIColor {return #colorLiteral(red: 0.7725490196, green: 0.7725490196, blue: 0.7725490196, alpha: 1)} // rgb 197, 197, 197
    static var rgb96_96_96      : UIColor {return #colorLiteral(red: 0.3764705882, green: 0.3764705882, blue: 0.3764705882, alpha: 1)} // rgb 96, 96, 96
    static var rgb252_76_76     : UIColor {return #colorLiteral(red: 0.9882352941, green: 0.2980392157, blue: 0.2980392157, alpha: 1)} // rgb 252, 76, 76
    static var rgb187_180_180   : UIColor {return #colorLiteral(red: 0.7333333333, green: 0.7058823529, blue: 0.7058823529, alpha: 1)} // rgb 187, 180, 180
    
    static var lightPeriwinkleTwo       : UIColor { return #colorLiteral(red: 0.8784313725, green: 0.8823529412, blue: 0.8941176471, alpha: 1) } // rgb 224 225 228
    static var rgb35_31_32_opacity      : UIColor {return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.5)} // rgb 35, 31, 32 ,alpha 0.5
    static var rgb35_31_32_opacity_7    : UIColor {return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.7)} // rgb 35, 31, 32 ,alpha 0.7
    static var rgb35_31_32_opacity4     : UIColor {return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.4)} // rgb 35, 31, 32 ,alpha 0.4
    static var rgb177_180_194_opacity_3 : UIColor {return #colorLiteral(red: 0.6941176471, green: 0.7058823529, blue: 0.7607843137, alpha: 0.35)} // rgb 177, 180, 194 ,alpha 0.35
    static var refreshControlColor      : UIColor { return #colorLiteral(red: 1, green: 0.862745098, blue: 0.9450980392, alpha: 1) } // rgb 255 220 241
    static var rgb35_31_32_opacity_6    : UIColor {return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.6)} // rgb 35, 31, 32 ,alpha 0.6
    static var rgb35_31_32_opacity_9    : UIColor {return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.9)} // rgb 35, 31, 32 ,alpha 0.9
    static var rgb109_114_120_opacity_9 : UIColor {return #colorLiteral(red: 0.4274509804, green: 0.4470588235, blue: 0.4705882353, alpha: 0.9)} // rgb 109, 114, 120
    static var chatgry                  : UIColor {return #colorLiteral(red: 0.9607843137, green: 0.9607843137, blue: 0.9607843137, alpha: 0.9)} // rgb 109, 114, 120
    static var purplebrown              : UIColor {return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.9)} // rgb 35 31 32
    static var chatMsgView              : UIColor {return #colorLiteral(red: 0.4525486827, green: 0.8567831516, blue: 1, alpha: 0.4) }
    static var calendarCellColor        : UIColor {return #colorLiteral(red: 0.4509803922, green: 0.8549019608, blue: 1, alpha: 1) }
    static var pickerSelection       : UIColor {return #colorLiteral(red: 0.4525486827, green: 0.8567831516, blue: 1, alpha: 0.4934797222) }
    static var spinnerColor          : UIColor {return #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1) }
    static var paleGreyForPuur      : UIColor { return #colorLiteral(red: 0.9568627451, green: 0.9607843137, blue: 0.9647058824, alpha: 0.2827646684) }//rgb 244 245 246
    static var tagbackGround      : UIColor { return #colorLiteral(red: 0.2588235294, green: 0.5137254902, blue: 1, alpha: 0.25) }//rgb 244 245 246
    static var disabledTimercolor : UIColor{ return #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.25) }
    
    //
    static var puuriColor : UIColor{ return #colorLiteral(red: 0.2039215686, green: 0.7803921569, blue: 0.3490196078, alpha: 1) }

    
    // MARK: Comment Details Colors
    //=================================
    
    static var rgb101_98_98      : UIColor { return #colorLiteral(red: 0.3960784314, green: 0.3843137255, blue: 0.3843137255, alpha: 1) }//rgb 101 98 98
    static var rgb239_239_239    : UIColor { return #colorLiteral(red: 0.937254902, green: 0.937254902, blue: 0.937254902, alpha: 1) }//rgb 239 239 239
    static var rgb66_131_255     : UIColor { return #colorLiteral(red: 0.2588235294, green: 0.5137254902, blue: 1, alpha: 1) }//rgb 66 131 255
    static var rgb215_215_215    : UIColor { return #colorLiteral(red: 0.8431372549, green: 0.8431372549, blue: 0.8431372549, alpha: 1) }//rgb 215 215 215
    static var mentionColor     : UIColor { return #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1) }//rgb 66 131 255
    static var mentionTextColor     : UIColor { return #colorLiteral(red: 0.2588235294, green: 0.5137254902, blue: 1, alpha: 1) }//rgb 66 131 255
    
    static var purplee     : UIColor { return #colorLiteral(red: 0.3098039329, green: 0.01568627544, blue: 0.1294117719, alpha: 1) }//rgb 66 131 255
    static var bluee     : UIColor { return #colorLiteral(red: 0.3960784314, green: 0.3607843137, blue: 0.9529411765, alpha: 1) }//rgb 66 131 255

    static var darkGreen     : UIColor { return #colorLiteral(red: 0.1960784346, green: 0.3411764801, blue: 0.1019607857, alpha: 1) }//rgb 66 131 255
    static var brownn     : UIColor { return #colorLiteral(red: 0.5882352941, green: 0.2941176471, blue: 0, alpha: 1) }//rgb 66 131 255
    
    static var starYello     : UIColor { return #colorLiteral(red: 0.8941176471, green: 0.6588235294, blue: 0.1098039216, alpha: 1) }//rgb 66 131 255

    static func getColor(_ name: String) -> UIColor {
        return UIColor(named: name) ?? UIColor()
    }
    
    static func goldColor() -> UIColor {
        return UIColor(red: 212/255, green: 175/255, blue: 55/255, alpha: 1.0)
    }
    
}
