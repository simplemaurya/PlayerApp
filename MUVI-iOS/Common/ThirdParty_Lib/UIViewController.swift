//
//  UIViewControllerExtension.swift
//  SlideMenuControllerSwift
//
//  Created by Yuji Hato on 1/19/15.
//  Copyright (c) 2015 Yuji Hato. All rights reserved.
//

import UIKit
import Muvi6APISDK

extension UIViewController {
    
    @available(iOS 16.0, *)
    func requestGeometryUpdate(for windowScene: UIWindowScene?, with orientations: UIInterfaceOrientationMask) {
        
        guard let currentWindowScene = windowScene else { return }
        currentWindowScene.requestGeometryUpdate(.iOS(interfaceOrientations: orientations)) { error in
            print(error)
        }
    }
    
    func setNavigationBarItem() {
        
        self.addLeftBarButtonWithImage(UIImage(named: "menu")!)
        // self.addRightBarButtonWithImage(UIImage(named: "menu")!)
        self.slideMenuController()?.removeLeftGestures()
        self.slideMenuController()?.removeRightGestures()
        self.slideMenuController()?.addLeftGestures()
        self.slideMenuController()?.addRightGestures()
        
    }
    
    
    func removeNavigationBarItem() {
        // self.navigationItem.leftBarButtonItem = nil
        self.navigationItem.rightBarButtonItem = nil
        self.slideMenuController()?.removeLeftGestures()
        self.slideMenuController()?.removeRightGestures()
    }
    
    
    /// This method is used to get the size of cells for collection view.
    ///
    /// - Parameters:
    ///   - imageUrl: Image Url for calculating the size
    ///   - numberOfColumns: (Optional) It is required to show the number of colums for vertical scrolling.
    /// - Returns: It returns the cell size
    func getCollectionViewCellSize(imageUrl: String, _ isSeasonPage:Bool = false) -> CGSize{
        
        let portraitImageRatio: CGFloat = 10 / 7
        
        if imageUrl == ""{
            
            var width: CGFloat = 0.0
            var height: CGFloat = 0.0
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                
                let cellSpacing = CGFloat(8) //Define the space between each cell
                let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(5) //The total number of columns you want
                let totalCellSpace = cellSpacing * (numColumns - 1)
                let screenWidth = UIScreen.main.bounds.width
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                //height = 400.0 //whatever height you want
                height = (portraitImageRatio  * width )
                
            } else {
                
                let cellSpacing = CGFloat(5) //Define the space between each cell
                let leftRightMargin = CGFloat(6) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                
                let totalCellSpace = cellSpacing * (numColumns - 2)
                let screenWidth = UIScreen.main.bounds.width - 10
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                
                height = (portraitImageRatio  * width )
            }
            print("Width and height ####\(width) , \(height)")
            return CGSize(width: width, height: height)
        }
        var numColumns: CGFloat = 0.0
        if isSeasonPage{
            numColumns = CGFloat(2)
        }else{
            numColumns = CGFloat(3)
        }
        var width: CGFloat = 0.0
        var height: CGFloat = 0.0
        var isPotrait = true
        var imageSizeWidth: CGFloat = 0.0
        var imageSizeHeight: CGFloat = 0.0
        let url = URL(string: imageUrl)
        
        let nsd = NSData(contentsOf: url!)
        if nsd != nil {
            let image = UIImage(data: nsd! as Data)
            
            imageSizeWidth = (image?.size.width) ?? 0.0
            imageSizeHeight = (image?.size.height) ?? 0.0
            
            if(((imageSizeWidth) / (imageSizeHeight)) < 1){
                
                isPotrait = true
            }
            else{
                isPotrait = false
            }
            
        }
        else {
            let image = UIImage(named: "logo")
            imageSizeWidth = (image?.size.width) ?? 170
            imageSizeHeight = (image?.size.height) ?? 95

            if(((imageSizeWidth) / (imageSizeHeight)) < 1){

                isPotrait = true
            }
            else{
                isPotrait = false
            }
        }
        
        if isPotrait
        {
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                
                let cellSpacing = CGFloat(8) //Define the space between each cell
                let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(5) //The total number of columns you want
                let totalCellSpace = cellSpacing * (numColumns - 1)
                let screenWidth = UIScreen.main.bounds.width
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                //height = 400.0 //whatever height you want
//                height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
                height = (portraitImageRatio  * width )
                
            } else {
                
                let cellSpacing = CGFloat(5) //Define the space between each cell
                let leftRightMargin = CGFloat(6) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                
                let totalCellSpace = cellSpacing * (numColumns - 2)
                let screenWidth = UIScreen.main.bounds.width - 10
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                
                height = (portraitImageRatio  * width )
            }
//            if UIDevice.current.deviceType == .iPhone6S || UIDevice.current.deviceType == .iPhone6 || UIDevice.current.deviceType == .iPhone7 || UIDevice.current.deviceType == .iPhone6SPlus || UIDevice.current.deviceType == .iPhone6Plus || UIDevice.current.deviceType == .iPhone7Plus
//            {
//                if(UIDevice.current.orientation.isLandscape){
//
//                    let cellSpacing = CGFloat(2) //Define the space between each cell
//                    let leftRightMargin = CGFloat(10) //If defined in Interface Builder for "Section Insets"
//                    let numColumns = CGFloat(4) //The total number of columns you want
//
//                    let totalCellSpace = cellSpacing * (numColumns - 2)
//                    let screenWidth = UIScreen.main.bounds.width
//                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//
//                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
//
//                }
//                else{
//                    let cellSpacing = CGFloat(2) //Define the space between each cell
//                    let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
//                    let numColumns = numColumns //The total number of columns you want
//
//                    let totalCellSpace = cellSpacing * (numColumns - 1)
//                    let screenWidth = UIScreen.main.bounds.width - 10
//                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//                    height = (((imageSizeHeight) / (imageSizeWidth) ) * width )
//
//                }
//            }
//            else  if UIDevice.current.deviceType == .iPhone5 || UIDevice.current.deviceType == .iPhone5S || UIDevice.current.deviceType == .iPhoneSE || UIDevice.current.deviceType == .iPhone4 || UIDevice.current.deviceType == .iPhone4S
//            {
//                if(UIDevice.current.orientation.isLandscape){
//
//                    let cellSpacing = CGFloat(5) //Define the space between each cell
//                    let leftRightMargin = CGFloat(10) //If defined in Interface Builder for "Section Insets"
//                    let numColumns = CGFloat(2) //The total number of columns you want
//
//                    let totalCellSpace = cellSpacing * (numColumns - 2)
//                    let screenWidth = UIScreen.main.bounds.width - 10
//                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//
//
//                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
//                }
//                else{
//                    let cellSpacing = CGFloat(2) //Define the space between each cell
//                    let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
//                    let numColumns = numColumns //The total number of columns you want
//
//                    let totalCellSpace = cellSpacing * (numColumns - 1)
//                    let screenWidth = UIScreen.main.bounds.width - 10
//                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//
//                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
//                }
//            }
//
//
//            else if UIDevice.current.userInterfaceIdiom == .pad
//            {
//                let cellSpacing = CGFloat(8) //Define the space between each cell
//                let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
//                let numColumns = CGFloat(4) //The total number of columns you want
//                let totalCellSpace = cellSpacing * (numColumns - 1)
//                let screenWidth = UIScreen.main.bounds.width
//                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//                //height = 400.0 //whatever height you want
//                height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
//
//
//            }
//            else{
//                if(UIDevice.current.orientation.isLandscape){
//
//                    let cellSpacing = CGFloat(0) //Define the space between each cell
//                    let leftRightMargin = CGFloat(10) //If defined in Interface Builder for "Section Insets"
//                    let numColumns = CGFloat(2) //The total number of columns you want
//
//                    let totalCellSpace = cellSpacing * (numColumns - 2)
//                    let screenWidth = UIScreen.main.bounds.width
//                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//
//
//                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
//
//                }
//                else{
//                    let cellSpacing = CGFloat(2) //Define the space between each cell
//                    let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
//                    let numColumns = numColumns //The total number of columns you want
//                    let totalCellSpace = cellSpacing * (numColumns - 1)
//                    let screenWidth = UIScreen.main.bounds.width - 10
//                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
//                    //height = 400.0 //whatever height you want
//                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
//
//
//                }
//
//            }
            
        } else {
            print("landscape")
            
            if UIDevice.current.userInterfaceIdiom == .phone || UIDevice.current.deviceType == .notAvailable{
                print("UIDevice.current.orientation:\(UIDevice.current.orientation.isLandscape)")
                if(UIDevice.current.orientation.isLandscape){
                    let cellSpacing = CGFloat(1) //Define the space between each cell
                    let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                    let numColumns = CGFloat(2) //The total number of columns you want
                    
                    let totalCellSpace = cellSpacing * (numColumns - 1)
                    let screenWidth = UIScreen.main.bounds.width
                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                    
                    //height = 145.0
                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
                    print("Width and height \(width) , \(height)")
                }
                else{
                    let cellSpacing = CGFloat(1) //Define the space between each cell
                    let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                    let numColumns = CGFloat(2) //The total number of columns you want
                    
                    let totalCellSpace = cellSpacing * (numColumns - 1)
                    let screenWidth = UIScreen.main.bounds.width - 10
                    width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                    
                    height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
                    print("Width and height \(width) , \(height)")
                }
                
                //whatever height you want
            }
            if UIDevice.current.userInterfaceIdiom == .pad
            {
                
                let cellSpacing = CGFloat(8) //Define the space between each cell
                let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                let totalCellSpace = cellSpacing * (numColumns - 1)
                let screenWidth = UIScreen.main.bounds.width
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                // height = width - 110 //whatever height you want
                height = (((imageSizeHeight) / (imageSizeWidth) )  * width )
                print("Width and height")
                print(width)
                print(height)
                
            }
                    
        }
        return CGSize(width: width, height: height)
    }
    
    
    func setNavigationBarMenu(viewController: ViewControllerType, titleText: String, navigationMenus: [NavigationBarButtons] = [NavigationBarButtons]()){
        let backButton  = UIBarButtonItem(image: UIImage(named: "back_icon"), style: .plain, target: self, action: #selector(self.dismissViewController))
        backButton.accessibilityIdentifier = "back"
        
        let searchButton = UIBarButtonItem(image: UIImage(named: "searchnew"), style: .plain, target: self, action: #selector(ViewAllController.searchOption(_:)))
        searchButton.accessibilityIdentifier = "search"
        
        let filterButton = UIBarButtonItem(image: UIImage(named: "funnel"), style: .plain, target: self, action: #selector(ViewAllController.filterOption(_:)))
        filterButton.accessibilityIdentifier = "funnel"
        
//        let googleCastButton = GCKUICastButton(frame: CGRect(x: 0, y: 0, width: 28, height: 28))
//        googleCastButton.tintColor = UIColor.navBarItemColorChange()
//        let chromeCastButton = UIBarButtonItem(customView: googleCastButton)
        //if UserDefaults.standard.string(forKey: "is_notification_enabled") == "1"{
        
        let image = UIImage(named: "notification")
        let button4 = UIButton(type: .custom)
        if let knownImage = image {
            button4.frame = CGRect(x: 0.0, y: 0.0, width: knownImage.size.width, height: knownImage.size.height)
        }
        else {
            button4.frame = CGRect.zero;
        }
        button4.setBackgroundImage(image, for: UIControl.State())
        
        button4.accessibilityIdentifier = "notify_bell"
        let newBarButton = ENMBadgedBarButtonItem(customView: button4, value: "\(UserDefaults.standard.integer(forKey: "countt") )")
        newBarButton.badgeValue = "\(UserDefaults.standard.integer(forKey: "countt") )"
        //}
        
        switch viewController {
        case .homeVewController:
            self.navigationItem.title = titleText
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
            self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
            self.navigationItem.titleView?.backgroundColor = UIColor.red
            navigationItem.setLeftBarButton(backButton, animated: false)
            break;
        case .viewAllVewController:
            self.navigationItem.title = titleText
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
            self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
            self.navigationItem.titleView?.backgroundColor = UIColor.clear
            navigationItem.setLeftBarButton(backButton, animated: false)
            var rightNavigationItems = [UIBarButtonItem]()
            for items in 0..<navigationMenus.count{
                switch navigationMenus[items]{
                case .filterButton:
                    rightNavigationItems.append(filterButton)
                    break;
                case .searchButton:
                    rightNavigationItems.append(searchButton)
                    break;
                case .notificationBell:
                    rightNavigationItems.append(newBarButton)
                    break;
                default:
                    break;
                    
                }
            }
            navigationItem.setRightBarButtonItems(rightNavigationItems, animated: false)
            break;
        case .detailsPageVewController:
            
            break;
        case .defaultVewController:
            self.navigationItem.title = titleText
            self.navigationController?.navigationBar.isTranslucent = false
            self.navigationController?.navigationBar.tintColor = UIColor.navBarItemColorChange()
            self.navigationController?.navigationBar.titleTextAttributes = [ NSAttributedString.Key.font: UIFont.navBarFont(),NSAttributedString.Key.foregroundColor : UIColor.navBarItemColorChange()]
            self.navigationItem.titleView?.backgroundColor = UIColor.clear
            navigationItem.setLeftBarButton(backButton, animated: false)
            break;
        }
    }
    @objc func dismissViewController(){
        self.dismiss(animated: false, completion: nil)
    }
    
    func getLevelConfig(){
        ApiGateway.shared.getLevelConfig() { _, _, _ in}
    }
    /* Duplicate
    func getContentLevel(structureUuid: String) -> Int{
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
    }*/
    
    func getLevelStructure(structureUuid: String) -> [Int:String] {
        let levelConfigCacheData = CacheData.getCacheData(with: CacheOperation.cacheAPIName.levelConfig.value)
        var levelDict = [Int:String]()
        
        if let levelConfigData = levelConfigCacheData {
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let levelConfigData = try decoder.decode(LevelConfigOutputResponse.self, from: levelConfigData)
                let levelConfigHeading = levelConfigData.data?.contentSettings
                
                levelConfigHeading?.levelStructures?.map({
                    if  $0.structureUuid == structureUuid{
                        $0.levelStructureDetail?.forEach({ data in
                            levelDict[data.level ?? 0] = data.levelName ?? ""
                        })
                    }
                })
                
            } catch let myJSONError {
                print(myJSONError)
            }
        }
        
        return levelDict
    }
    
}


/// This is used to decide the type of
///
/// - homeVewController: It indicates the home viewcontroller
/// - viewAllVewController: It indicates the viewall controller
/// - detailsPageVewController: It indicates the details page viewcontroller
/// - defaultVewController: It indicates the rest view controllers where right menu is not required
public enum ViewControllerType{
    case homeVewController, viewAllVewController, detailsPageVewController, defaultVewController
}

public enum NavigationBarButtons{
    case backButton, menuButton, chromeCastButton, filterButton, searchButton, notificationBell
}

extension UIViewController {
    func sortChildContents(childList: [ContentList], contentType: Int) -> [ContentList]? {
        var childWithURL = [ContentList]()
        
        if contentType == 1 {
            for child in childList {
                if child.videoDetails?.fileUrl != nil && (child.videoDetails?.isFeed == false || child.videoDetails?.isFeed == nil) {
                    childWithURL.append(child)
                }
            }
        }
        else if contentType == 2 {
            for child in childList {
                if child.audioDetails?.fileUrl != nil && (child.audioDetails?.isFeed == false || child.audioDetails?.isFeed == nil) {
                    childWithURL.append(child)
                }
            }
        }
        
        return childWithURL
    }
    
    func fetchNotDownloadContents(parentuuid: String, childList: [ContentList], completion: @escaping ([ContentList]) -> Void) {
        var notDownloadedContents = [ContentList?](repeating: nil, count: childList.count)
        let bulkdownload = BulkDownload()
        var checkedItems = 0
        let totalItems = childList.count

        if totalItems == 0 {
            completion([])
            return
        }

        let group = DispatchGroup()  // Create a DispatchGroup to track the async calls
        var isCompletionCalled = false // Flag to ensure completion is called once

        for (index, child) in childList.enumerated() {
            group.enter()  // Enter the group for each async call
            
            bulkdownload.getNotDownloadContentsModels(parentUUID: parentuuid, contentUUID: child.contentUuid ?? "") { notDownloaded in
                
                if notDownloaded == true {
                    notDownloadedContents[index] = child  // Store the result at the correct index
                }
                checkedItems += 1

                group.leave()  // Leave the group after the async task is done
            }
        }

        // After all async tasks are completed, call the completion handler
        group.notify(queue: .main) {
            // Only call completion once, if it hasn't been called already
            if !isCompletionCalled {
                isCompletionCalled = true
                // Filter out the nil values, this will give the list in the correct order
                let result = notDownloadedContents.compactMap { $0 }
                completion(result)
            }
        }
    }


}

extension UIViewController{
  func resizeImage(_ image: UIImage, maxSize: CGFloat) -> UIImage {
    let aspectRatio = image.size.width / image.size.height
    
    let newSize: CGSize
    if image.size.width > image.size.height {
      newSize = CGSize(width: maxSize, height: maxSize / aspectRatio)
    } else {
      newSize = CGSize(width: maxSize * aspectRatio, height: maxSize)
    }
    
    UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
    image.draw(in: CGRect(origin: .zero, size: newSize))
    let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()
    
    return resizedImage!
  }
}
