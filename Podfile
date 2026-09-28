# Uncomment the next line to define a global platform for your project
platform :ios, '13.0'

target 'Puur' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!
  
  # Pods for Puur
  pod 'SwiftyJSON'
  pod 'NVActivityIndicatorView', '~> 4.8.0'
  pod 'IQKeyboardManagerSwift'
  pod 'Kingfisher'
  pod 'AWSCore'
  pod 'AWSS3'
  pod 'SKPhotoBrowser'
  pod 'SwiftKeychainWrapper'
  pod 'FBSDKLoginKit'
  pod 'GoogleSignIn'
  pod 'SkyFloatingLabelTextField', '~> 3.0'
  pod 'SKCountryPicker'
  pod 'FSCalendar'
  pod 'FloatRatingView', '~> 4'
  pod 'Loaf'
  pod "BSImagePicker", "~> 3.1"
  pod 'FBSDKShareKit'
  pod 'ActiveLabel'
  pod 'Mentions'
  pod 'Branch'

  # add the Firebase pod for Google Analytics
  pod 'Firebase/Analytics'
  pod 'Firebase/Database'
  pod 'Firebase/Auth'
  pod 'Firebase/Messaging'
  pod 'Firebase/Crashlytics'
  
  #Sinch
#  pod 'SinchRTC'
  pod 'RealmSwift'
  pod 'KDCircularProgress'
  
  #Agora
   pod 'AgoraRtcEngine_iOS','4.6.0'
  
  pod 'Socket.IO-Client-Swift'
  pod 'CryptoSwift'
  
  #Giphy
  
  pod 'Giphy'

end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings["EXCLUDED_ARCHS[sdk=iphonesimulator*]"] = "arm64 i386"
      config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '11.0'
      config.build_settings['inhibit_all_warnings'] = 'YES'
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end

