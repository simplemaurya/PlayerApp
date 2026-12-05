//
//  CategoryRow.swift
//  TwoDirectionalScroller
//
//  Created by Robert Chen on 7/11/15.
//  Copyright (c) 2015 Thorn Technologies. All rights reserved.
//

import UIKit
import Muvi6APISDK

protocol CellSelectionDelegate: AnyObject {
    func gotoDetailsPage(destination: ActionBarNavController)
    func gotoDetailsPage(destination: UIViewController)
    func handleChildContentClick(index: Int, section: Int)
    func handleChildContentClickForCategoryCell(content: ContentList)
    func gotoMiniPlayerPage(destination: UIViewController)
    func showAlertMessage(msg: String)
    func showNoVideoMessage()
    func goToShortsPlayer(contentList:ContentList,sectionId:String)
}

class CategoryRow : UITableViewCell {
    @IBOutlet weak var collectionView: UICollectionView!
    weak var delegateDetailsPage: CellSelectionDelegate?
    let targetName = Bundle.main.infoDictionary?["CFBundleName"] as? String ?? ""
    
    var currentSection : Int = 0
    var sectionData: FeatureContentListModel!
    func fillData(sectionData: FeatureContentListModel) {
        self.sectionData = sectionData
        collectionView.reloadData()
    }
    // Variable used for accessing delegate class
    let appD = UIApplication.shared.delegate as! AppDelegate
    // Variable used for activityIndicator
    var activityIndicator : NVActivityIndicatorView!
    // Variable used for accessing Controller()
    var objectC = Controller()
   
}

extension CategoryRow : UICollectionViewDataSource {
    
   
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard sectionData != nil, sectionData.sectionContentList != nil else { return 0 }
        return (sectionData.sectionContentList?.contentList?.count ?? 0) > 5 ? 5 : (sectionData.sectionContentList?.contentList?.count ?? 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! AppStoreCollectionViewCell
        cell.accessibilityIdentifier = "content" + String(describing:indexPath.row + 1)
        collectionView.backgroundColor = UIColor.appbackgroundColor()
        //UIFont.btnViewAll()
        
        cell.appNameLabel.isHidden = true
        cell.gradient.isHidden = true
        cell.playIcon.isHidden = true
        cell.appNameLabel.font = UIFont.btnViewAll()
        cell.appNameLabel.text = self.sectionData.sectionContentList?.contentList?[indexPath.item].contentName
        cell.appIconImageView.backgroundColor = UIColor.gray
       
        let allowedLabel = getContentLevel(structureUuid: self.sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? "")
        
        if allowedLabel == 3 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType == 2 {
            if (self.sectionData.sectionContentList?.contentList?[indexPath.item].isParent == 0 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentLevel == 2) && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid != nil {
                cell.playIcon.isHidden = false
            } else {
                cell.playIcon.isHidden = true
            }
        }
        else if allowedLabel == 2 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType == 2 {
            if self.sectionData.sectionContentList?.contentList?[indexPath.item].isParent == 0 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid != nil{
                cell.playIcon.isHidden = false
            } else {
                cell.playIcon.isHidden = true
            }
        }
        
        /*
        if self.sectionData.sectionContentList?.contentList?[indexPath.item].isParent == 0 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType == 2  && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid != nil{
            cell.playIcon.isHidden = false
        } else {
            cell.playIcon.isHidden = true
        }
        */
        
        let posterUrl = self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        if posterUrl == "" {
            cell.appIconImageView.image = nil
            cell.appIconImageView.backgroundColor = UIColor.gray
            cell.appNameLabel.isHidden = false
        } else {
            
            cell.appIconImageView.kf.setImage(with: URL(string: self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                if let error = error {
                    
                    print("Error: \(error)")
                    cell.appIconImageView.backgroundColor = UIColor.gray
                    cell.appNameLabel.isHidden = false
                }else  if image == nil {
                    
                    cell.appIconImageView.backgroundColor = UIColor.gray
                    cell.appNameLabel.isHidden = false
                    
                }
                else  if image != nil {
                    cell.appNameLabel.isHidden = true
                    // cell.appIconImageView.contentMode = .scaleAspectFit
                    cell.appIconImageView.contentMode = .scaleAspectFill
                    cell.appIconImageView.backgroundColor = UIColor.clear
                    
                }
            })
            
        }
        
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
       collectionView.isUserInteractionEnabled = false
        
        self.appD.multipartUUIDDict.removeAll()
        //  let is_play_list = sectionData.contentData?[indexPath.item].is_play_list
        // let play_list_type = sectionData.contentData?[indexPath.item].play_list_type
        let contentTypeId = sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType
        let is_parent = sectionData.sectionContentList?.contentList?[indexPath.item].isParent
        let is_episode = ""
        let content_level = sectionData.sectionContentList?.contentList?[indexPath.item].contentLevel
        let contentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
        //sectionData.contentList?[indexPath.item].contentEpisode
        //|| contentTypeId == "2" || contentTypeId == "4"
        //           let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
        //                    let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
        //
        //                    destination.permalink = sectionData.contentList?[indexPath.item].contentUuid
        //                    destination.name = sectionData.contentList?[indexPath.item].contentName ?? ""
        //                    destination.poster = sectionData.contentList?[indexPath.item].posters?.website?[0].fileUrl
        //                    if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected
        //                    {
        //                        print("google cast connected")
        //                        destination.appD.isReadyToCast = true
        //                    }
        //                    else{
        //                        destination.appD.isReadyToCast = false
        //                    }
        //
        //
        //                    let navigationController = ActionBarNavController(rootViewController: destination)
        //        //            if #available(iOS 13.0, *) {
        //        //                let appearance = UINavigationBarAppearance()
        //        //                appearance.configureWithDefaultBackground()
        //        //                UINavigationBar.appearance().standardAppearance = appearance
        //        //            } else {
        //        //                // Fallback on earlier versions
        //        //            }
        //                     navigationController.modalPresentationStyle = .fullScreen
        //                     delegateDetailsPage?.gotoDetailsPage(destination: navigationController)
        if contentTypeId == 1 && is_parent == 1
        {
            print(indexPath.section)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
            destination.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
            destination.name = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
            delegateDetailsPage?.gotoDetailsPage(destination: destination)
        }
        
        else if is_parent == 0 &&  sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid != nil {
            delegateDetailsPage?.handleChildContentClick(index: indexPath.item, section: currentSection)
        }
        else if (is_parent == 0 && contentTypeId == 2)  || (is_parent == 1 && contentTypeId == 2){
            let destination = EpsisodeDetailsViewController(nibName: "EpsisodeDetailsViewController", bundle: nil)
            destination.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
            destination.structureUuid = sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? ""
            //self.appD.multipartUUIDDict[0] = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
            //destination.Isparent = is_parent
            
            //For single part aod content
            if is_parent == 0 {
                self.appD.multipartUUIDDict[0] = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
                destination.Isparent = is_parent ?? 0
            }
            else {
                destination.Isparent = is_parent ?? 0
            }
            
            delegateDetailsPage?.gotoDetailsPage(destination: destination)
        }
        else if contentTypeId == 1 && is_parent == 0 && content_level == 0
        {
            print(indexPath.section)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "DetailsPage") as! DetailsPage
            
            destination.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
            destination.name = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
            destination.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected
            {
                print("google cast connected")
                destination.appD.isReadyToCast = true
            }
            else{
                destination.appD.isReadyToCast = false
            }
            
            delegateDetailsPage?.gotoDetailsPage(destination: destination)
            
        }
        // This is the normal flow of multipart page
        else if contentTypeId == 3
        {
            print(indexPath.section)
            let storyboard = UIStoryboard(name: "Main", bundle: Bundle.main)
            let destination = storyboard.instantiateViewController(withIdentifier: "EpisodeDetailsSingle") as! EpisodeDetailsSingle
            destination.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
            destination.name = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
            delegateDetailsPage?.gotoDetailsPage(destination: destination)
        }
        ///:- Will be uncommented later when API for child content ready
        //        if contentTypeId == "3" && is_episode == "1"
        //        {
        //            delegateDetailsPage?.handleChildContentClick(index: indexPath.item, section: currentSection)
        //        }
        
    }
    }
    


extension CategoryRow : UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//           var width: CGFloat = 0.0
//           var height: CGFloat = 0.0
//           var isPotrait = true
//           var imageSizeWidth: CGFloat = 0.0
//           var imageSizeHeight: CGFloat = 0.0
//         if ((sectionData.contentList?[0].posters?.mobileApps?[0].fileUrl!.contains("/no-image."))!)
//                {
//                    isPotrait = true
//         }else{
//        let url = URL(string: sectionData.contentList?[0].posters?.website?[0].fileUrl ?? "")
//
//        let nsd = NSData(contentsOf: url!)
//        if nsd != nil {
//            let image = UIImage(data: nsd! as Data)
//
//            imageSizeWidth = (image?.size.width) ?? 0.0
//            imageSizeHeight = (image?.size.height) ?? 0.0
//
//
//
//            if(((imageSizeWidth) / (imageSizeHeight)) < 1){
//
//                isPotrait = true
//            }
//            else{
//                isPotrait = false
//            }
//
//        }
//        else{
//            let image = UIImage(named: "logo")
//            imageSizeWidth = (image?.size.width) ?? 0.0
//            imageSizeHeight = (image?.size.height) ?? 0.0
//
//
//
//            if(((imageSizeWidth) / (imageSizeHeight)) < 1){
//
//                isPotrait = true
//            }
//            else{
//                isPotrait = false
//            }
//
//        }
//        if isPotrait{
//             return CGSize(width: 140, height: 200)
//        }else{
//            return CGSize(width: 170, height: 95)
//        }
//
       
//        if ((sectionData.contentList?[0].posters?.mobileApps?[0].fileUrl!.contains("/no-image."))!)
//        {
//            print("no-image ha ha ha")
//            return CGSize(width: 140, height: 200)
//        } else {
//            let url = URL(string: sectionData.contentList?[0].posters?.website?[0].fileUrl ?? "")
//
//            let nsd = NSData(contentsOf: url!)
//
//            if nsd != nil {
//
//                let image = UIImage(data: nsd! as Data)
//
//                let h = image?.size.height ?? 0
//                let w = image?.size.width ?? 0
//                print("ok image ha ha ha")
//                if w>h {
//                    return CGSize(width: 170, height: 95)
//                }
//
//                else {
//                    return CGSize(width: 140, height: 200)
//                }
//            }
//        }

        return sectionData.cellSize ?? CGSize(width: 140, height: 200)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    
}

extension CategoryRow {
    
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
    }
}
