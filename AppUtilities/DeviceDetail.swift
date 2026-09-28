//
//  DeviceDetail.swift
//  Created by Admin on 17/06/2020.
//
 
import UIKit
import SwiftyJSON
import SwiftKeychainWrapper

struct DeviceDetail {

    /// Enum - NetworkTypes
    enum NetworkType: String {
        case _2G = "2G"
        case _3G = "3G"
        case _4G = "4G"
        case lte = "LTE"
        case wifi = "Wifi"
        case none = ""
    }

    /// Device Model
    static var deviceModel: String {
        return getDeviceModel()//UIDevice.current.model
    }
    
    static var country: String {
        return getCountry()//UIDevice.current.model
    }

    /// OS Version
    static var osVersion: String {
        return UIDevice.current.systemVersion
    }

    /// Platform
    static var platform: String {
        return UIDevice.current.systemName
    }

    /// Device Id
    static var deviceId: String {
        return UIDevice.current.identifierForVendor?.uuidString ?? "12345"
        //KeychainWrapper.standard.string(forKey: Keys.deviceId) ?? "123456"
    }

    /// IP Address
    static var ipAddress: String? {

        return getWiFiAddress()
    }

    /// Network Type
//    static var networkType: NetworkType {
//
//        return getNetworkType
//    }

    static var currentCountryCode: String {
        guard let code = Locale.current.regionCode else { return "us" }
        return code.lowercased()
    }

    static var deviceToken = "5460BC11-2C8E-4D17-B77C-C8DE9882FFB1"

    static var fcmToken = ""
    static var voipToken = ""

    /// Get Network Type
    private static var getNetworkType: NetworkType {

        if let statusBar = UIApplication.shared.value(forKey: "statusBar"), let foregroundView = (statusBar as AnyObject).value(forKey: "foregroundView") {

            let subviews = (foregroundView as AnyObject).subviews
            for subView in subviews! {

                if subView.isKind(of: NSClassFromString("UIStatusBarDataNetworkItemView")!) {

                    if let value = subView.value(forKey: "dataNetworkType") {

                        switch JSON(value).intValue {
                        case 0: return NetworkType.none
                        case 1: return NetworkType._2G
                        case 2: return NetworkType._3G
                        case 3: return NetworkType._4G
                        case 4: return NetworkType.lte
                        case 5: return NetworkType.wifi
                        default: return NetworkType.none
                        }
                    }
                }
            }
        }
        return NetworkType.none
    }

    /// Get Wifi Address
    fileprivate static func getWiFiAddress() -> String? {
        var address: String?

        // Get list of all interfaces on the local machine:
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        if getifaddrs(&ifaddr) == 0 {

            // For each interface ...
            var ptr = ifaddr
            while ptr != nil {
                defer { ptr = ptr?.pointee.ifa_next }

                let interface = ptr?.pointee

                // Check for IPv4 or IPv6 interface:
                let addrFamily = interface?.ifa_addr.pointee.sa_family
                if addrFamily == UInt8(AF_INET) || addrFamily == UInt8(AF_INET6) {

                    // Check interface name:
                    if let name = String(validatingUTF8: (interface?.ifa_name)!), name == "en0" {

                        // Convert interface address to a human readable string:
                        var addr = interface?.ifa_addr.pointee
                        var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                        getnameinfo(&addr!, socklen_t((interface?.ifa_addr.pointee.sa_len)!),
                            &hostname, socklen_t(hostname.count),
                            nil, socklen_t(0), NI_NUMERICHOST)
                        address = String(cString: hostname)
                    }
                }
            }
            freeifaddrs(ifaddr)
        }

        return address
    }
    // Function to get the device model name
    private static func getDeviceModel() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)

        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }

        // Map the identifier to the device model name
        switch identifier {
        case "iPhone1,1":   return "iPhone"
        case "iPhone1,2":   return "iPhone 3G"
        case "iPhone2,1":   return "iPhone 3GS"
        case "iPhone3,1", "iPhone3,2", "iPhone3,3":   return "iPhone 4"
        case "iPhone4,1":   return "iPhone 4S"
        case "iPhone5,1", "iPhone5,2":   return "iPhone 5"
        case "iPhone5,3", "iPhone5,4":   return "iPhone 5C"
        case "iPhone6,1", "iPhone6,2":   return "iPhone 5S"
        case "iPhone7,2":   return "iPhone 6"
        case "iPhone7,1":   return "iPhone 6 Plus"
        case "iPhone8,1":   return "iPhone 6S"
        case "iPhone8,2":   return "iPhone 6S Plus"
        case "iPhone8,4":   return "iPhone SE (1st generation)"
        case "iPhone9,1", "iPhone9,3":   return "iPhone 7"
        case "iPhone9,2", "iPhone9,4":   return "iPhone 7 Plus"
        case "iPhone10,1", "iPhone10,4":   return "iPhone 8"
        case "iPhone10,2", "iPhone10,5":   return "iPhone 8 Plus"
        case "iPhone10,3", "iPhone10,6":   return "iPhone X"
        case "iPhone11,2":   return "iPhone XS"
        case "iPhone11,4", "iPhone11,6":   return "iPhone XS Max"
        case "iPhone11,8":   return "iPhone XR"
        case "iPhone12,1":   return "iPhone 11"
        case "iPhone12,3":   return "iPhone 11 Pro"
        case "iPhone12,5":   return "iPhone 11 Pro Max"
        case "iPhone12,8":   return "iPhone SE (2nd generation)"
        case "iPhone13,1":   return "iPhone 12 mini"
        case "iPhone13,2":   return "iPhone 12"
        case "iPhone13,3":   return "iPhone 12 Pro"
        case "iPhone13,4":   return "iPhone 12 Pro Max"
       
        case "iPhone14,1":   return "iPhone 13"
        case "iPhone14,2":   return "iPhone 13 Pro"
        case "iPhone14,3":   return "iPhone 13 Pro Max"

        case "iPhone15,1":   return "iPhone 14"
        case "iPhone15,2":   return "iPhone 14 Pro"
        case "iPhone15,3":   return "iPhone 14 Pro Max"
            
        case "iPhone16,1":   return "iPhone 15"
        case "iPhone16,2":   return "iPhone 15 Pro"
        case "iPhone16,3":   return "iPhone 15 Pro Max"


        default: return identifier
        }
    }
    
    private static func getCountry() -> String {
        if let countryCode = Locale.current.regionCode {
            let countryName = Locale.current.localizedString(forRegionCode: countryCode) ?? "Unknown"
            print("Country Code: \(countryCode)")
            print("Country Name: \(countryName)")
            return "Country: \(countryName)(\(countryCode))"
        } else {
            print("Unable to determine the country.")
            return ""
        }
    }
}
