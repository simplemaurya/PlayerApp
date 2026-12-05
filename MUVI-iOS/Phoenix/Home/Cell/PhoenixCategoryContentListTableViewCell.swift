//
//  PhoenixCategoryContentListTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 06/01/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixCategoryContentListTableViewCell: UITableViewCell {
    
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var categoryContentCollectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeight: NSLayoutConstraint!
    let appD = UIApplication.shared.delegate as! AppDelegate
    var splashScreenViewModel = SplashScreenViewModel()
    var permalink = ""
    var fromShorts = false
  
    var contentList : [ContentList]! {
        didSet {
            self.categoryContentCollectionView.reloadData()
            
            //Set The Collection View - Height Constraints
            let height = categoryContentCollectionView.collectionViewLayout.collectionViewContentSize.height
            collectionViewHeight.constant = height
            self.layoutIfNeeded()
        }
    }
    
    weak var delegateDetailsPage: CellSelectionDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.categoryContentCollectionView.backgroundColor = UIColor.clear
        self.categoryContentCollectionView.delegate = self
        self.categoryContentCollectionView.dataSource = self
        self.categoryContentCollectionView.register(UINib(nibName: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL)
    }
    
    func isContentInPartnerRow(index: Int,contentData:[ContentList]) -> Bool {
        let isPortrait = CellSize.shared.checkPortrait(imageUrl: contentData[0].posters?.mobileApps?[0].fileUrl ?? "")
        let numberOfItemsInRow = (UIDevice.current.userInterfaceIdiom == .pad) ? (isPortrait ? 5: 3) : (isPortrait ? 3: 2)
        let row = index/numberOfItemsInRow

        var indexArray: [Int] = []
        
        for number in 0...contentData.count-1 {
            if number/numberOfItemsInRow == row {
                indexArray.append(number)
            }
        }

        var partnerAvailable = false
        
        for myIndex in indexArray {
            partnerAvailable = isPartnerRow(index: myIndex,contentData: contentData) || partnerAvailable
        }

        return partnerAvailable
    }
        
    func isPartnerRow(index: Int,contentData:[ContentList]) -> Bool {
        guard index < contentData.count else { return false }
        if contentData[index].userType == UDKey.ROLE_PARTNER && UserDefaults.standard.string(forKey: "partner_portal") == "1" { return true }
        return false
    }
}

extension PhoenixCategoryContentListTableViewCell : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (self.contentList ?? [ContentList]()).count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        return configCategoryContentsCell(collectionView, cellForItemAt: indexPath)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
     
      guard MuviTemplate.shared.activeTemplate != .Raiden else {
          let cellSize = CellSize.shared.getLandscapeCellSize(forShorts: fromShorts)
          return CGSize(width: cellSize.width, height: cellSize.height)
      }
          let cellSize = CellSize.shared.getPortrateCellSize(forShorts: fromShorts)
          return CGSize(width: cellSize.width, height: cellSize.height)
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let contentTypeId = self.contentList[indexPath.item].contentAssetType
        let contentUuid = self.contentList[indexPath.item].contentUuid
        let allowedLevel = getContentLevel(structureUuid: self.contentList[indexPath.item].structureUuid ?? "")
        let contentRootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
        let contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
        let isPlayList = self.contentList[indexPath.item].isPlaylist
        
        let ugcType = self.contentList[indexPath.item].ugcType

      if (contentTypeId == 1 && ugcType == 2 ) {
        delegateDetailsPage?.goToShortsPlayer(contentList :self.contentList[indexPath.item],sectionId:self.permalink)
          return
      }
      
      if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLevel == 0 ) && isPlayList == 0 {
            //Single Part - VOD
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
            viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
            viewController.contentType = self.contentList[indexPath.item].contentAssetType ?? 1
            viewController.name = self.contentList[indexPath.item].contentName ?? ""
            viewController.poster = self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            viewController.isComingFromSettings = true
            
            if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = self.contentList[indexPath.item].userType, userType != "" {
                viewController.userType = userType
            }
            self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 1 && allowedLevel == 2 ) && isPlayList == 0 {
            //MARK: - Go To Multipart Video Page
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
            viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
            viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
            viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
            if ( self.contentList[indexPath.item].contentParentUuid ?? "" == ""){
                viewController.contentParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
            }else{
                viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
            }
            viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
            viewController.path = self.contentList[indexPath.item].path ?? ""
            viewController.poster = self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            viewController.isComingFromSettings = true
            
            if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = self.contentList[indexPath.item].userType, userType != "" {
                viewController.userType = userType
            }
            self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 1 && allowedLevel == 3 ) && isPlayList == 0 {
            //MARK: - Go To Multipart Video Page
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
            viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
            viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
            viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
            viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
            viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
            viewController.path = self.contentList[indexPath.item].path ?? ""
            viewController.poster = self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            viewController.isComingFromSettings = true
            
            if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = self.contentList[indexPath.item].userType, userType != "" {
                viewController.userType = userType
            }
            self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 2 && allowedLevel == 0) && isPlayList == 0 {
            //Audio Single Part
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
            viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
            viewController.name = self.contentList[indexPath.item].contentName ?? ""
            viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = self.contentList[indexPath.item].userType, userType != "" {
                viewController.userType = userType
            }
            self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 2 && allowedLevel == 2) && isPlayList == 0{
            if (contentParentUuid == contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid) {
                
                if self.appD.airplayConnected == true {
                    window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                
                //Child Audio -
                delegateDetailsPage?.handleChildContentClickForCategoryCell(content: self.contentList[indexPath.item])
            } else {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = (self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
                viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
                viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
                viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
                viewController.path = self.contentList[indexPath.item].path ?? ""
                
                if allowedLevel == 3 {
                    viewController.isSeason = true
                }
                
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        } else if (contentTypeId == 2 &&  allowedLevel == 3) && isPlayList == 0 {
            if (contentParentUuid != contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
                
                if self.appD.airplayConnected == true {
                    window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                    return
                }
                
                //Child Audio
                delegateDetailsPage?.handleChildContentClickForCategoryCell(content: self.contentList[indexPath.item])
            } else {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = (self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
                viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
                viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
                viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
                viewController.path = self.contentList[indexPath.item].path ?? ""
                if allowedLevel == 3 {
                    viewController.isSeason = true
                }
                viewController.hidesBottomBarWhenPushed = true
                
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        }
        else if (contentTypeId == 6 && allowedLevel == 0 && isPlayList == 0){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixDocumentDetailsViewController
        viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
        viewController.name = self.contentList[indexPath.item].contentName ?? ""
        viewController.poster = (self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
        viewController.hidesBottomBarWhenPushed = true
        
        if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
        if let userType = self.contentList[indexPath.item].userType, userType != "" {
            viewController.userType = userType
        }
        
            self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        }else if (contentTypeId == 6 && allowedLevel == 2 && isPlayList == 0) || (contentTypeId == 6 && allowedLevel == 3 && isPlayList == 0){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(
                withIdentifier: Storyboard.PHOENIX_MULTIPART_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartDocumentDetailsViewController
            viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
            viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
            viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
            if allowedLevel == 2, (self.contentList[indexPath.item].contentParentUuid ?? "" == ""){
                viewController.contentParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
            } else {
                viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
            }
            viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
            viewController.path = self.contentList[indexPath.item].path ?? ""
            viewController.poster = (self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
            
            if allowedLevel == 2 {
                viewController.mainParentUuid = self.contentList[indexPath.item].contentUuid ?? ""
            }
            viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = self.contentList[indexPath.item].userType, userType != "" {
                viewController.userType = userType
            }
            
            self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        }
        //MARK: - Go To Document PlayList
        else if (contentTypeId == 6 && isPlayList == 1) {
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(
                  withIdentifier: Storyboard.PHOENIX_DOCUMENT_PLAYLIST_VC) as! PhoenixDocumentPlayListViewContoller
        viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
        viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
        viewController.contentDesc = self.contentList[indexPath.item].contentDesc ?? ""
        viewController.poster = self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
       }
        else if (contentTypeId == 2 && isPlayList == 1) {
        //MARK: - Go To Audio PlayList
        //Audio Single Part
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_PLAYLIST_AUDIO_VC) as! PhoenixAudioPlayListViewController
        viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
        viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
        viewController.contentDesc = self.contentList[indexPath.item].contentDesc ?? ""
        viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
          
          if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
              viewController.contentCreatedBy = contentCreatedBy
          }
          if let userType = self.contentList[indexPath.item].userType, userType != "" {
              viewController.userType = userType
          }
        self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      } else if (contentTypeId == 1 && isPlayList == 1){
        //MARK: - Video Play List
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_VIDEO_PLAYLIST_VC) as! PhoenixVideoPlaylistViewController
        viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
        viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
        viewController.contentDesc = self.contentList[indexPath.item].contentDesc ?? ""
        viewController.poster = self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
          
          if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
              viewController.contentCreatedBy = contentCreatedBy
          }
          if let userType = self.contentList[indexPath.item].userType, userType != "" {
              viewController.userType = userType
          }
        self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
      else if (contentTypeId == 7) {
        //MARK: - Channel Content List
        let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsPageViewController, from: .EPG) as! EPGDetailsPageViewController
        viewController.permalink =  self.contentList[indexPath.item].contentUuid ?? ""
        viewController.contentName =  self.contentList[indexPath.item].contentName ?? ""
      //  viewController.contentDesc =  self.contentList[indexPath.item].contentDesc ?? ""
        viewController.banner =  self.contentList[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.poster =  self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        if let data = self.appD.channelDetails {
            viewController.channelDetails = data
        }
        viewController.hidesBottomBarWhenPushed = true
        delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
      //MARK: - Get Content Level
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
    
    //MARK: - Category Contents Collection View Cell
    func configCategoryContentsCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> PhoenixContentListingCollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_CONTENTLISTING_COLLECTIONVIEW_CELL, for: indexPath) as! PhoenixContentListingCollectionViewCell
        cell.contentPartnerDetailView.isHidden = true
        cell.viewLabel.isHidden = true
        
        if self.contentList[indexPath.item].isParent == 0  && self.contentList[indexPath.item].contentParentUuid != nil && self.contentList[indexPath.item].contentAssetType == 2 {
            cell.playIcon.isHidden = false
        } else {
            cell.playIcon.isHidden = true
        }
       // cell.backgroundColor = UIColor.gray
        cell.layer.cornerRadius = 4.0
        cell.clipsToBounds = true
        cell.layer.masksToBounds = true
        cell.contentList = self.contentList[indexPath.item]
       
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    @objc func partnerViewTapped(_ sender:UITapGestureRecognizer){
        let index = sender.view?.tag
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_CONTENT_PARTNER, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_PARTNER_DETAILSPAGE_VIEWCONTROLLER) as! PartnerDetailsPageViewController
        let contentPartner =  self.appD.partnerDetailArr.filter{$0.userUuid == self.contentList[index!].contentCreatedBy}
        if contentPartner.count > 0{
            viewController.contentPartner = contentPartner[0]
        }
        
        viewController.hidesBottomBarWhenPushed = true
        delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
}
