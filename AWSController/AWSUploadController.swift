//
//  AWSUploadController.swift
//  PUUR
//
//  Created by Appinventiv on 15/04/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation
import UIKit
import AWSS3
import AVKit
import PhotosUI

typealias progressBlock = (_ progress: Double) -> Void //2
typealias completionBlock = (_ response: String?, _ error: Error?) -> Void //3

class AWSS3Manager {
    
    static let bucketName = AppConstants.s3BucketName.rawValue
    
    
    //MARK: Setting S3 server with the credentials...
    //MARK: =========================================
    //    class func setupAmazonS3(withPoolID poolID: String) {
    //        let credentialsProvider = AWSCognitoCredentialsProvider( regionType: .USEast1,identityPoolId: poolID)
    //        let configuration = AWSServiceConfiguration(region: .USEast1, credentialsProvider: credentialsProvider)
    //        AWSServiceManager.default().defaultServiceConfiguration = configuration
    //    }
    
    class func setupAmazonS3(withPoolID poolID: String) {
        let credentialsProvider = AWSCognitoCredentialsProvider( regionType: .USEast1,identityPoolId: poolID)
        guard let awsConfig = AWSServiceConfiguration(region: .USEast1, credentialsProvider: credentialsProvider) else { return }
        
        let transferConfig = AWSS3TransferUtilityConfiguration()
        transferConfig.isAccelerateModeEnabled = true
        AWSS3TransferUtility.register(with: awsConfig, transferUtilityConfiguration: transferConfig, forKey: "transfer-acceleration")
        
        let configuration = AWSServiceConfiguration(region: .USEast1, credentialsProvider: credentialsProvider)
        AWSServiceManager.default().defaultServiceConfiguration = configuration
    }
    
    
    
    // Upload image using UIImage object
    //==================================
    class func uploadImage(uniqueIdentifier: String = "",image: UIImage, progress: progressBlock?, completion: completionBlock?) {
        guard let imageData = image.jpegData(compressionQuality: 0.7) else {
            let error = NSError(domain:"", code:402, userInfo:[NSLocalizedDescriptionKey: "invalid image"])
            completion?(nil, error)
            return
        }
        
        let tmpPath = NSTemporaryDirectory() as String
        let width = Int(image.size.width)
        let height = Int(image.size.height)
        let name = "\(Int(Date().timeIntervalSince1970))_\("IMG")_\(height)_\(width).jpeg"
        
        let filePath = tmpPath + "/" + name
        let fileUrl = URL(fileURLWithPath: filePath)
        
        do {
            try imageData.write(to: fileUrl)
            self.uploadfile(fileUrl: fileUrl, fileName: name, contenType: "image", progress: progress, completion: completion)
        } catch {
            let error = NSError(domain:"", code:402, userInfo:[NSLocalizedDescriptionKey: "invalid image"])
            completion?(nil, error)
        }
    }
    

    class func encodeVideo(videoUrl: URL, outputUrl: URL? = nil, resultClosure: @escaping (URL?) -> Void ) {
        let asset = AVURLAsset(url: videoUrl)
        
        guard let docDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let fileActualNamee = videoUrl.deletingPathExtension().lastPathComponent
        let fileActualName = fileActualNamee.replace(string: "-", withString: "")
        var fileNameInDocDir = "\(fileActualName).mp4"
        var completePath = docDir.appendingPathComponent(fileNameInDocDir)
        
        // Handle existing file with the same name
        if FileManager.default.fileExists(atPath: completePath.path) {
            fileNameInDocDir = "\(fileActualName)_1.mp4"
            completePath = docDir.appendingPathComponent(fileNameInDocDir)
            if FileManager.default.fileExists(atPath: completePath.path) {
                do {
                    try FileManager.default.removeItem(atPath: completePath.path)
                } catch {
                    resultClosure(nil)
                    return
                }
            }
        }

        // Use an efficient compression preset
        if let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetMediumQuality) {
            exportSession.outputURL = completePath
            exportSession.outputFileType = .mp4
            exportSession.shouldOptimizeForNetworkUse = true
            
            let start = CMTimeMakeWithSeconds(0.0, preferredTimescale: 0)
            let range = CMTimeRangeMake(start: start, duration: asset.duration)
            exportSession.timeRange = range
            
            exportSession.exportAsynchronously {
                switch exportSession.status {
                case .failed:
                    print("Export failed: \(exportSession.error?.localizedDescription ?? "Unknown error")")
                    resultClosure(nil)
                case .cancelled:
                    print("Export cancelled")
                    resultClosure(nil)
                case .completed:
                    print("Export completed successfully. URL: \(completePath.absoluteString)")
                    resultClosure(completePath)
                default:
                    break
                }
            }
        } else {
            resultClosure(nil)
        }
    }
    
    class func deleteFile(_ filePath:URL) {
        guard FileManager.default.fileExists(atPath: filePath.path) else{
            return
        }
        do {
            try FileManager.default.removeItem(atPath: filePath.path)
        }catch{
            printDebug("Unable to delete")
        }
    }
    
    class func deleteAllProcessedFiles(){
        guard let docDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path else{return}
        do{
            var contents = try FileManager.default.contentsOfDirectory(atPath: docDir)
            contents.removeAll(where: {$0.starts(with: ".")})
            try contents.forEach { (file) in
                try FileManager.default.removeItem(atPath: "\(docDir)/\(file)")
            }
        }catch let err{
            printDebug(err.localizedDescription)
        }
    }
    // Upload video from local path url
    class func uploadVideo(videoUrl: URL,randomCode:String="",alreadyEncoded:Bool = false, progress: progressBlock?, completion: completionBlock?) {
        if alreadyEncoded{
            let fileName = self.getUniqueFileName(fileUrl: videoUrl)
            self.uploadfile(isVideo: true,randomCode: randomCode,fileUrl: videoUrl, fileName: fileName, contenType: "video", progress: progress, completion: completion)
        }else{
            encodeVideo(videoUrl: videoUrl, outputUrl: nil) { (url) in
                guard let url = url else{return}
                let fileName = self.getUniqueFileName(fileUrl: url)
                self.uploadfile(isVideo: true,randomCode: randomCode,fileUrl: url, fileName: fileName, contenType: "video", progress: progress, completion: completion)
            }
        }
        
    }
    
    // Upload auido from local path url
    class func uploadAudio(audioUrl: URL, progress: progressBlock?, completion: completionBlock?) {
        let fileName = self.getUniqueFileName(fileUrl: audioUrl)
        self.uploadfile(fileUrl: audioUrl, fileName: fileName, contenType: "audio", progress: progress, completion: completion)
    }
    
    
    // Upload files like Text, Zip, etc from local path url
    class func uploadOtherFile(fileUrl: URL, conentType: String, progress: progressBlock?, completion: completionBlock?) {
        let fileName = self.getUniqueFileName(fileUrl: fileUrl)
        self.uploadfile(fileUrl: fileUrl, fileName: fileName, contenType: conentType, progress: progress, completion: completion)
    }
    
    class func uploadGifFile(imageURL:URL,fileName:String, conentType: String, progress: progressBlock?, completion: completionBlock?) {
        
        let tmpPath = NSTemporaryDirectory() as String
        let name = "\(Int(Date().timeIntervalSince1970))_\(fileName)"
        let filePath = tmpPath + name
        let fileUrl = URL(fileURLWithPath: filePath)
        printDebug(fileUrl)
        
        do {
            let gifImage = try Data(contentsOf: imageURL)
            try gifImage.write(to: fileUrl)
            self.uploadfile(fileUrl: fileUrl, fileName: name, contenType: conentType, progress: progress, completion: completion)
            // self.deleteFile(fileUrl)
        } catch {
            let error = NSError(domain:"", code:402, userInfo:[NSLocalizedDescriptionKey: "invalid image"])
            completion?(nil, error)
        }
    }
    
    
    
    // Get unique file name
    class func getUniqueFileName(fileUrl: URL) -> String {
        let fileExtension = (URL(fileURLWithPath: fileUrl.absoluteString).pathExtension)
        var strExt: String = ""
        strExt += "." + fileExtension
        return (ProcessInfo.processInfo.globallyUniqueString + (strExt))
    }
    
    //MARK:- AWS file upload
    //=======================
    class private func uploadfile(isVideo:Bool=false,randomCode:String="",fileUrl: URL, fileName: String, contenType: String, progress: progressBlock?, completion: completionBlock?) {
        // Upload progress block
        let expression = AWSS3TransferUtilityUploadExpression()
        expression.setValue("public-read", forRequestHeader: "x-amz-acl")
        expression.setValue("public-read", forRequestParameter: "x-amz-acl")
        let fullFileName = fileName.replace(string: "-", withString: "")
        var publicURL = ""
     
        if isVideo{
            publicURL =   "post/" + "\(randomCode)" + "-"  + fullFileName
        }else{
            publicURL =  fileName
        }

        expression.progressBlock = {(task, awsProgress) in
            //printDebug(awsProgress.fractionCompleted)
            progress?(awsProgress.fractionCompleted)
        }
      
        // Completion block
        var completionHandler: AWSS3TransferUtilityUploadCompletionHandlerBlock?
        completionHandler = { (task, error) -> Void in
            DispatchQueue.global(qos: .background).async {
                if error == nil {
                    if isVideo{
                       // let randomCode = CommonFunctions.randomizeCode(tileArraySize: 10)
                       // let currentTimeStmap = CommonFunctions.currentTimestampString()
                        publicURL = publicURL
                        //"post/" + "\(randomCode)" + "\(currentTimeStmap)" + "-"  + fullFileName
                    }else{
                         publicURL = AppConstants.s3cloudFront + fileName
                    }

                    printDebug("Uploaded to:\(String(describing: publicURL))")
                    completion?(publicURL, nil)
                } else {
                    completion?(nil, error)
                }
            }
        }
        
        // Start uploading using AWSS3TransferUtility
        guard let transferUtility = AWSS3TransferUtility.s3TransferUtility(forKey: "transfer-acceleration") else { return }

        transferUtility.uploadFile(fileUrl, bucket: bucketName, key: publicURL, contentType: contenType, expression: expression, completionHandler: completionHandler).continueWith { (task) -> Any? in
            if let error = task.error {
                CommonFunctions.hideActivityLoaderCreatePost()
                printDebug("error is: \(error.localizedDescription)")
            }
            if let _ = task.result {
                // your uploadTask
            }
            return nil
        }
    }
    
    // MARK :- Cancel All uploads
    class func cancelAllUploads() {
    }
}
extension UIImage {
    
    func upload(uniqueIdentifier: String = "",progress: progressBlock?, completion: completionBlock?) {
        AWSS3Manager.uploadImage(uniqueIdentifier: uniqueIdentifier, image: self, progress: progress, completion: completion)
    }
}

