//
//  NameInitials.swift
//  Puur
//
//  Created by Admin on 14/10/23.
//

import Foundation
import UIKit

/**
 The class that generates circular UIImage objects.
 */
public class IPImage: NSObject {
    
    //MARK: - Properties
    /**
     Input text. The first letter from the first and last word (depending on number of words) will be text at the center of the image.
    */
    public var text:String = ""
    
    private var _radius:Double = 0
    private var _length:Double = 0
    
    /**
     Radius of the circular image
    */
    public var radius:Double {
        get {
            return _radius
        }
        set {
            _radius = newValue
            _length = _radius * 2
        }
    }
    
    /**
     Font for the text.
     
     If it is not initialized before `generateImage()`, it will be assigned with a value:
     
         UIFont.systemFont(ofSize: CGFloat(radius))
    */
    public var font:UIFont?
    
    /**
     Color for the text.
     
     If it is not initialized before `generateImage()`, it will default to `UIColor.white`
     */
    public var textColor:UIColor?
    
    /**
     Fill color of the circular image.
     
     If it is not initialized before `generateImage()`, it will default to `UIColor.gray`
     */
    public var backgroundColor:UIColor?
    
    //MARK: - Initailization
    /**
     Initialize an IPImage object. The default value of `radius` is 25. `text` is empty.
    */
    public convenience override init() {
        self.init(text: "", radius: 25)
    }
    
    /**
     Initialize an IPImage object.
     
     - Parameters:
         - text: Source of the initials
         - radius: Circular image radius
     */
    public convenience init(text: String, radius: Double) {
        self.init(text: text, radius: radius, font: nil)
    }
    
    /**
     Initialize an IPImage object.
     
     - Parameters:
         - text: Source of the initials
         - radius: Circular image radius
         - font: Font for the text at the center
     */
    public convenience init(text: String, radius: Double, font: UIFont?) {
        self.init(text: text, radius: radius, font: font, textColor: nil, randomBackgroundColor: false)
    }
    
    /**
     Initialize an IPImage object.
     
     - Parameters:
         - text: Source of the initials
         - radius: Circular image radius
         - textColor: Color of the text at the center
         - randomBackgroundColor: Randomized fill color
     */
    public init(text: String, radius: Double, font: UIFont?, textColor: UIColor?, randomBackgroundColor: Bool) {
        super.init()
        
        self.text = text
        self.radius = radius
        self.textColor = AppColors.whiteLoaderBkgroundColor
        self.backgroundColor = randomInitialColor(char: text.lowercased().first)
        
        if let aFont = font {
            if aFont.pointSize > CGFloat(radius) {
                self.font = UIFont(name: aFont.fontName, size: CGFloat(radius))
            } else {
                self.font = font
            }
        } else {
            self.font = UIFont.systemFont(ofSize: CGFloat(radius))
        }
        
    }
    
    /**
     Initialize an IPImage object.
     
     - Parameters:
         - text: Source of the initials
         - radius: Circular image radius
         - textColor: Color of the text at the center
         - backgroundColor: Randomized fill color
     */
    public init(text: String, radius: Double, font: UIFont?, textColor: UIColor?, backgroundColor: UIColor?) {
        super.init()
        
        self.text = text
        self.radius = radius
        self.textColor = AppColors.whiteLoaderBkgroundColor
        self.backgroundColor = randomInitialColor(char: text.lowercased().first)//backgroundColor ?? .lightGray
        
        if let aFont = font {
            if aFont.pointSize > CGFloat(radius) {
                self.font = UIFont(name: aFont.fontName, size: CGFloat(radius))
            } else {
                self.font = font
            }
        } else {
            self.font = UIFont.systemFont(ofSize: CGFloat(radius))
        }
        
    }
    
    //MARK: - Private
    private func randomInitialColor(char: Character?) -> UIColor {

        guard let char else {
            return UIColor.ColorEnum.brown.toColor()
        }
       
        switch char{
        case "a", "b", "c", "d", "e":
            return UIColor.ColorEnum.theme.toColor()
        case "f", "g", "h", "i", "j":
            return UIColor.ColorEnum.purple.toColor()
        case "k", "l", "m", "n", "o":
            return UIColor.ColorEnum.blue.toColor()
        case "p", "q", "r", "s", "t":
            return UIColor.ColorEnum.darkGreen.toColor()
//        case "u", "v", "w", "x", "y","z":
//            return UIColor.ColorEnum.theme.toColor()
        default:
            return UIColor.ColorEnum.brown.toColor()
            
        }
    }
    
    
    private func setupView() -> UIView {
        
        let view = UIView(frame: CGRect(x: 0, y: 0, width: _length, height: _length))
        view.backgroundColor = backgroundColor
        view.addSubview(setupLabel())
        rounded(view: view)
        
        return view
    }
    
    private func setupLabel() -> UILabel {
        
        let label = UILabel(frame: CGRect(x: 0, y: 0, width: _length, height: _length))
        label.text = initials()
        label.font = font
        label.textColor = AppColors.whiteLoaderBkgroundColor
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.1
        label.allowsDefaultTighteningForTruncation = true
        return label
        
    }
    
    private func rounded(view: UIView) {
        
        let width = view.frame.width
        let mask = CAShapeLayer()
        mask.path = UIBezierPath(ovalIn: CGRect(x: view.bounds.midX - width / 2, y: view.bounds.midY - width / 2, width: width, height: width)).cgPath
        view.layer.mask = mask
        
//        //TESTING
//        view.layer.shouldRasterize = true
//        view.layer.rasterizationScale = UIScreen.main.scale
        
    }
    
    //MARK: - Text Generation
    
    /**
     Generates the initials from the value of `text`. For example:
     
         text = "Harry"
     
     the result will be: **H**. If:
     
         text = "Harry Potter"
     
     the result will be: **HP**. And, if:
     
         text = "Harry Potter Jr."
     
     the result will be **HJ**.
     
     
     - Returns: String which is one or two charaters long depending on the number of words in `text`.
    */
    public func initials() -> String {
        
        let names = text.trimmingCharacters(in: .whitespacesAndNewlines).components(separatedBy: " ")
            
        if names.count > 1 {
            
            let firstName = names[0]
            let lastName = names[names.count - 1]
            
            let firstNameInitial = String(firstName[firstName.startIndex]).uppercased()
            let lastNameInitial = String(lastName[lastName.startIndex]).uppercased()
            return (firstNameInitial + lastNameInitial)
            
        } else {
            
            if text == "" {
                return ""
            }
            
            let firstName = text
//            let firstNameInitial =  String(firstName[firstName.startIndex]).uppercased()
            let firstNameInitial = String(firstName.prefix(2)).uppercased()
            return firstNameInitial
        }
        
    }
    
    //MARK: - Image Generation
    
    /**
     Call to generate the resulting image.
     
     - Returns: Circular image
    */
    public func generateImage() -> UIImage? {

        let view = setupView()
        return view.asImage()
    }
    
    
}
extension UIView {

    // Using a function since `var image` might conflict with an existing variable
    // (like on `UIImageView`)
//    func asImage() -> UIImage {
//        let renderer = UIGraphicsImageRenderer(bounds: bounds)
//        return renderer.image { rendererContext in
//            layer.render(in: rendererContext.cgContext)
//        }
//    }
    func asImage() -> UIImage {
        if #available(iOS 10.0, *) {
            let renderer = UIGraphicsImageRenderer(bounds: bounds)
            return renderer.image { rendererContext in
                layer.render(in: rendererContext.cgContext)
            }
        } else {
            UIGraphicsBeginImageContext(self.frame.size)
            self.layer.render(in:UIGraphicsGetCurrentContext()!)
            let image = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return UIImage(cgImage: image!.cgImage!)
        }
    }
}



extension Array {
  func randomElement() -> Element {
    return self[Int(arc4random_uniform(UInt32(self.count)))]
  }
}

extension UIColor {
  enum ColorEnum: String {
    case theme   // = "red"
    case purple // = "green"
    case blue  // = "blue"
    case darkGreen  // = "pink"
    case brown

    func toColor() -> UIColor {
      switch self {
      case .theme:
          return AppColors.mentionColor
      case .purple:
          return AppColors.purplee
      case .blue:
          return AppColors.bluee
      case .darkGreen:
          return AppColors.darkGreen
      case .brown:
          return AppColors.brownn
      }
    }
  }

  static func fromString(name: String) -> UIColor? {
    return ColorEnum(rawValue: name)?.toColor()
  }
}
