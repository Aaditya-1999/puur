//
//  OnboardConfirmationCongratulationVC.swift
//  Puur
//
//  Created by Admin on 19/11/20.
//

import UIKit

class OnboardConfirmationCongratulationVC: BaseVC {

    //MARK:- Outlets
    //===============
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var printButton: UIButton!
    @IBOutlet weak var saveToButton: UIButton!
    
    //MARK:- View Life Cycle Method
    //==============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if error != nil {
               let cameraUnavailableAlertController = UIAlertController (title: "Photo Library Unavailable", message: "Please check to see if device settings doesn't allow photo library access", preferredStyle: .alert)

               let settingsAction = UIAlertAction(title: "Settings", style: .destructive) { (_) -> Void in
                let settingsUrl = NSURL(string:UIApplication.openSettingsURLString)
                   if let url = settingsUrl {
                       UIApplication.shared.open(url as URL, options: [:], completionHandler: nil)
                   }
               }
               let cancelAction = UIAlertAction(title: "Okay", style: .default, handler: nil)
               cameraUnavailableAlertController .addAction(settingsAction)
               cameraUnavailableAlertController .addAction(cancelAction)
               self.present(cameraUnavailableAlertController , animated: true, completion: nil)

        } else {
            CommonFunctions.showToastWithMessage("PUUR MAP has been saved to your photos.")
            DispatchQueue.delay(3.0) { [weak self] in
                guard self != nil else { return }
                let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                self?.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    //MARK:- IBAction
    //================
    @IBAction func printTapped(_ sender: UIButton) {
        
        guard let url = URL(string: AppUserDefaults.value(forKey: .puurMapurl).stringValue) else { return }
        let data = try? Data(contentsOf: url)
        if let imageData = data {
            guard let image = UIImage(data: imageData) else { return }
            let info = UIPrintInfo(dictionary:nil)
            info.outputType = UIPrintInfo.OutputType.general
            info.jobName = "PUUR MAP"
            
            let vc = UIPrintInteractionController.shared
            vc.printInfo = info
            
            vc.printingItem = image
            
            vc.present(from: self.view.frame, in: self.view, animated: true, completionHandler: nil)
        }
    }
    
    
    @IBAction func saveToPhotoTapped(_ sender: UIButton) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        guard let url = URL(string: AppUserDefaults.value(forKey: .puurMapurl).stringValue) else { return }
        let data = try? Data(contentsOf: url) 
        if let imageData = data {
            guard let image = UIImage(data: imageData) else { return }
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
        }
    }
}

extension OnboardConfirmationCongratulationVC {
    private func initialSetup() {
        setupColors()
        setupFonts()
        setupBorder()
        if AppUserDefaults.value(forKey: .puurMapurl).stringValue.isEmpty {
            getPuurMapUrl()
        }

    }
    
    private func setupColors() {
        printButton.borderColor = AppColors.rgb49_50_53
        saveToButton.borderColor = AppColors.rgb49_50_53
    }
    
    private func setupFonts() {
        printButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        saveToButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    private func setupBorder() {
        printButton.borderWidth = 0.8
        saveToButton.borderWidth = 0.8
    }
    
    private func getPuurMapUrl() {
        WebServices.getMasterClassVideo(params: [:],success: { [weak self] (json) in
            guard self != nil else { return }
            printDebug(json)
                AppUserDefaults.save(value: json[ApiKey.data][ApiKey.masterclassPuurmap][ApiKey.puurMapUrl].stringValue, forKey: .puurMapurl)
            
        }, failure: { [weak self] (err, code) in
            guard self != nil else { return }
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        })

    }
}
