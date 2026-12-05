//
//  ViewController+Extenssion.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 06/10/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK
import IQKeyboardManager

extension UIViewController{
    func setNavigation(title:String) -> UIBarButtonItem{
        let titleLabel = UILabel()
        
        if let header = VDHomePageData.shared.headerModel,
           let titleData = header.title, titleData != "" {
            titleLabel.setLabelDefaultProperty(text:  titleData,font: UIFont.lblBold().withSize(20),textColor: UIColor.textColor(),textAlignment: .center)
        } else {
            titleLabel.setLabelDefaultProperty(text:  title,font: UIFont.lblBold().withSize(20),textColor: UIColor.textColor(),textAlignment: .center)
        }
        
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        
        if targetName == "Starrrt App" {
            return UIBarButtonItem(customView: navigationLogoView())
        } else {
            
            if let header = VDHomePageData.shared.headerModel,
               header.headerArray.count > 0 {
                return UIBarButtonItem(customView: setNavigationLogoFromVD())
            } else {
                return UIBarButtonItem(customView: titleLabel)
            }
        }
    }
  
  func setShortsNavigation(title:String) -> UIBarButtonItem{
      let titleLabel = UILabel()
      
      titleLabel.setLabelDefaultProperty(text:  title,font: UIFont.lblBold().withSize(20),textColor: UIColor.textColor(),textAlignment: .center)
     
      return UIBarButtonItem(customView: titleLabel)
      
  }
    
    //MARK: - VD Image Logo Ratio Calculate
    func getImageWtoHRatio(urlImg: String) -> CGFloat {
        var imageSizeWidth: CGFloat = 0.0
        var imageSizeHeight: CGFloat = 0.0
        let url = URL(string: urlImg)
        let nsd = NSData(contentsOf: url!)
        let image = UIImage(data: nsd! as Data)
        imageSizeWidth = (image?.size.width) ?? 0.0
        imageSizeHeight = (image?.size.height) ?? 0.0
        let ratio : CGFloat = imageSizeWidth / imageSizeHeight
        return ratio
    }
    
    //MARK: - Set the Navigation Logo From VD
    func setNavigationLogoFromVD() -> UIView {
        let containerView = UIView()
        if VDHomePageData.shared.headerModel.headerArray.count > 0 {
            let ratio = getImageWtoHRatio(urlImg: VDHomePageData.shared.headerModel.headerArray[0])
            let homeScreenImageView = UIImageView(frame: CGRect(x: 0, y: -20.0, width: 40 * ratio, height: 40))
            homeScreenImageView.kf.setImage(with: URL(string: VDHomePageData.shared.headerModel.headerArray[0]))
            homeScreenImageView.contentMode = .scaleAspectFit
            containerView.addSubview(homeScreenImageView)
            homeScreenImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor).isActive = true
            homeScreenImageView.trailingAnchor.constraint(greaterThanOrEqualTo: containerView.trailingAnchor).isActive = true
        }
        return containerView
    }
    
    
    //MARK: - Naviagtion Logo for Starrt App CS
    func navigationLogoView() -> UIView {
        let customImageView = UIImage(named: "homescreen_logo")
        //  customImageView.contentMode = .scaleAspectFit
        let customButton = UIButton(type: .custom)
        customButton.frame = CGRect(x: 0, y: 0, width: 70, height: 40)
        customButton.setBackgroundImage(customImageView, for: .normal)
        customButton.addTarget(self, action: #selector(PhoenixHomeViewController.onBarButtonItemClicked), for: .touchUpInside)
        
        
        //        let containerView = UIView()
        //
        //        let homeScreenImageView = UIImageView(frame: CGRect(x: -8.0, y: -20.0, width: 70, height: 40.0))
        //        homeScreenImageView.contentMode = .scaleAspectFit
        //
        //        homeScreenImageView.image = UIImage(named: "homescreen_logo")
        //        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.onBarButtonItemClicked))
        //        homeScreenImageView.addGestureRecognizer(tapGesture)
        //        containerView.addSubview(homeScreenImageView)
        //
        //        homeScreenImageView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor).isActive = true
        //        homeScreenImageView.trailingAnchor.constraint(greaterThanOrEqualTo: containerView.trailingAnchor).isActive = true
        
        
        return customButton
    }
    
    //MARK: - Set the Background Color
    func setBackgroundColor(backgroundColor:UIColor = UIColor.appbackgroundColor()){
        UIWindow(frame: UIScreen.main.bounds).backgroundColor = backgroundColor
        self.view.backgroundColor = backgroundColor
        self.view.window?.backgroundColor = backgroundColor
    }
    
    
    
    @objc func getContentLevel(structureUuid: String) -> Int{
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        var allowedLavel = 0
        if let levelConfigData = levelConfigCacheData {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                let levelConfigHeading = levelConfigData.data?.contentSettings
                levelConfigHeading?.levelStructures?.map({
                    if  $0.structureUuid == structureUuid{
                        allowedLavel = $0.allowedLevel ?? 0
                    }
                })
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        return allowedLavel
    }
    
    func updateTabbarStickyPlayerView(){
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            if let tabBarController = self.tabBarController as? PhoenixTabbarViewController{
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
            }
        }
        else if MuviTemplate.shared.activeTemplate == .Raiden {
            if let tabBarController = self.tabBarController as? RaidenTabbarViewController {
                tabBarController.updateAudioStricyPlayerPortion(viewController: self)
            }
        }
    }
    
    func pushPhoenixChoosePlanViewController(page: String, isMultipartContent: Bool = false){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_PAYMENT, bundle: Bundle.main)
        let paymentVc = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_CHOOSE_PLAN_VIEWCONTROLLER) as! PhoenixChoosePlanViewController
        paymentVc.page = page
        UserDefaults.standard.setValue("false", forKey: "subscribed")
        
        paymentVc.hidesBottomBarWhenPushed = true
        
        DispatchQueue.main.async {
            if let navigationController = self.navigationController {
                navigationController.pushViewController(paymentVc, animated: true)
            } else if let navigationController = self.tabBarController?.navigationController {
                navigationController.pushViewController(paymentVc, animated: true)
            } else if let navigationController = self.tabBarController?.selectedViewController as? UINavigationController {
                navigationController.pushViewController(paymentVc, animated: true)
            } else {
                let navigationController = UINavigationController(rootViewController: paymentVc)
                navigationController.modalPresentationStyle = .fullScreen
                self.present(navigationController, animated: true)
            }
        }
    }
    
    func updateAudioMiniViewForProfile(){
      //  let def = UserDefaults.standard
      //  if let audioMini = def.string(forKey: "showMini")
      let appD = UIApplication.shared.delegate as! AppDelegate
            if appD.isAudioPlaying{
            if MuviTemplate.shared.activeTemplate == .Phoenix {
                guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = false
            } else if MuviTemplate.shared.activeTemplate == .Raiden {
                guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                    return
                }
                tabBarController.audioStickyPlayer.isHidden = false
            }
        }
    }
    
    func hideAudioStickyPlayer(){
        if MuviTemplate.shared.activeTemplate == .Phoenix {
            guard let tabBarController = self.tabBarController as? PhoenixTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
        } else if MuviTemplate.shared.activeTemplate == .Raiden {
            guard let tabBarController = self.tabBarController as? RaidenTabbarViewController else{
                return
            }
            tabBarController.audioStickyPlayer.isHidden = true
        }
    }
    
    func showForceUpdateAlert() {
        let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
        if targetName == "Sapphire" {
            if let infoPlistPath = Bundle.main.path(forResource: "Sapphire-Info", ofType: "plist"),
               let infoDict = NSDictionary(contentsOfFile: infoPlistPath) as? [String: Any],
               let value = infoDict["Force_Update"] as? Bool {
                print("Key 'Force_Update' is in Info.plist ::: Value ::: \(value)")
                if value {
                    self.showUpdateAlertVC()
                } else {
                    print("Key 'Force_Update' is Not Added")
                    return
                }
            } else {
                print("Key 'Force_Update' not found in Info.plist")
            }
        }
        
        //For CS - Team : For other targets based on the customers requirements Call the method to show force update feature
        //self.showUpdateAlertVC()
    }
    
    func showUpdateAlertVC(){
        DispatchQueue.main.async {
            let alertController = UIAlertController(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE_REQUIRED), message: LanguageTranslation.shared.getLangString(key: LanguageKey.YOUR_VERSION_IS_OUT_OF_DATE), preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: LanguageTranslation.shared.getLangString(key: LanguageKey.UPDATE_NOW), style: .default) {_ in
                if let appURL = URL(string: Utility.shared.appstoreUrl) {
                    UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                }
            })
            self.present(alertController, animated: true, completion: nil)
        }
    }
    
    /// Displays a reusable confirmation alert.
    ///
    /// - Parameters:
    ///   - title: Alert title.
    ///   - message: Alert message.
    ///   - primaryTitle: Title for the primary action button.
    ///   - secondaryTitle: Title for the secondary action button. Default is "Cancel".
    ///   - primaryStyle: Style of the primary button. Default is `.default`.
    ///   - primaryHandler: Action executed when the primary button is tapped.
    ///   - secondaryHandler: Action executed when the secondary button is tapped.
    func showAlert(
        title: String,
        message: String,
        primaryTitle: String,
        secondaryTitle: String = "Cancel",
        primaryStyle: UIAlertAction.Style = .default,
        primaryHandler: (() -> Void)? = nil,
        secondaryHandler: (() -> Void)? = nil
    ) {
        
        // Create the alert controller
        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        // Secondary action (e.g., Cancel)
        let secondaryAction = UIAlertAction(
            title: secondaryTitle,
            style: .cancel
        ) { _ in
            secondaryHandler?()
        }
        
        // Primary action (e.g., Delete / Confirm )
        let primaryAction = UIAlertAction(
            title: primaryTitle,
            style: primaryStyle
        ) { _ in
            primaryHandler?()
        }
        
        // Add actions to the alert
        alertController.addAction(secondaryAction)
        alertController.addAction(primaryAction)
        
        // Present the alert
        present(alertController, animated: true)
    }

}

extension UIViewController {

    func disableIQKeyboardManager() {
        IQKeyboardManager.shared().isEnabled = false
    }

    func enableIQKeyboardManager() {
        IQKeyboardManager.shared().isEnabled = true
    }
}

extension UIView {
    
    func bindToKeyboard() {
        NotificationCenter.default.addObserver(self, selector:#selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    func removeKeyboard() {
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: self.window)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: self.window)
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameBeginUserInfoKey] as? NSValue)?.cgRectValue, let offset = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            print("~~~~~~~~~~~~\(keyboardSize.height)  \(offset.height)")
            UIView.animate(withDuration: 0.1, animations: { () -> Void in
                self.frame.origin.y = keyboardSize.height - offset.height
            })
        }
    }

    @objc func keyboardWillHide(notification: NSNotification) {
        if self.frame.origin.y != 0 {
                self.frame.origin.y = 0
            }
    }


}

extension UIViewController {
    
    func getRandomValue(from array: [Int], excluding excludedValues: Set<Int>) -> Int? {
        let filteredArray = array.filter { !excludedValues.contains($0) }
        return filteredArray.randomElement()
    }
    
    func arrayFromRange(start: Int, end: Int) -> [Int] {
        guard start <= end else { return [] }
        return Array(start...end)
    }
    
    func indexOfValue<T: Equatable>(in array: [T], value: T) -> Int? {
        return array.firstIndex(of: value)
    }

    func moveToPrefix(array: inout [Int], selectedNumber: Int) -> [Int] {
        if let index = array.firstIndex(of: selectedNumber) {
            let removedNumber = array.remove(at: index)
            array.insert(removedNumber, at: 0)
            return array
        }
        return[]
    }
    
    func loopAround(array: [Int], currentIndex: Int) -> (current: Int, prev: Int, next: Int) {
        let current = array[currentIndex]
        let prevIndex = (currentIndex - 1 + array.count) % array.count
        let nextIndex = (currentIndex + 1) % array.count
        let prev = array[prevIndex]
        let next = array[nextIndex]
        return (current, prev, next)
    }

}

extension UIView {
    
    func getRandomValue(from array: [Int], excluding excludedValues: Set<Int>) -> Int? {
        let filteredArray = array.filter { !excludedValues.contains($0) }
        return filteredArray.randomElement()
    }
    
    func arrayFromRange(start: Int, end: Int) -> [Int] {
        guard start <= end else { return [] }
        return Array(start...end)
    }
    
    func indexOfValue<T: Equatable>(in array: [T], value: T) -> Int? {
        return array.firstIndex(of: value)
    }

    func moveToPrefix(array: inout [Int], selectedNumber: Int) -> [Int] {
        if let index = array.firstIndex(of: selectedNumber) {
            let removedNumber = array.remove(at: index)
            array.insert(removedNumber, at: 0)
            return array
        }
        return[]
    }
    
    func loopAround(array: [Int], currentIndex: Int) -> (current: Int, prev: Int, next: Int) {
        let current = array[currentIndex]
        let prevIndex = (currentIndex - 1 + array.count) % array.count
        let nextIndex = (currentIndex + 1) % array.count
        let prev = array[prevIndex]
        let next = array[nextIndex]
        return (current, prev, next)
    }

}

extension UIViewController {
    func isOnlySubscriptionEnabled() -> Bool {
        if let value = UserDefaults.standard.value(forKey: "isOnlySubscriptionEnabled") as? Bool {
            return value
        } else {
            return false
        }
    }
}

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

extension UIViewController {
    @objc func canAutoRotate() -> Bool {
        return false
    }
}
