//
//  PhoenixRelatedContentTableViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 16/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

protocol RelatedContentDelegate: AnyObject {
    func gotoDetailsPage(destination: UIViewController)
    func handleChildContentClickAudio(content: ContentList)
}

class PhoenixRelatedContentTableViewCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout  {

    @IBOutlet weak var collectionView: UICollectionView!
    
    //Image Size Calculation
    var isPotrait = true
    var imageSizeWidth: CGFloat = 0.0
    var imageSizeHeight: CGFloat = 0.0
    var contentListModel =  ContentListingViewModel()
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var relatedContentList =  [RelatedContentList](){
        didSet{
            collectionView.delegate = self
            collectionView.dataSource = self
            // This cell is configured while its parent table view is reloading.
            // Reload on the next run-loop pass, once the collection view has its
            // final bounds, otherwise it can remain blank until the table scrolls.
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.collectionView.collectionViewLayout.invalidateLayout()
                self.collectionView.reloadData()
                self.collectionView.layoutIfNeeded()
            }
        }
    }
    weak var relatedContentDelegate: RelatedContentDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collectionView.register(UINib(nibName: "PhoenixRelatedContentCollectionViewCell", bundle:nil), forCellWithReuseIdentifier: "PhoenixRelatedContentCollectionViewCell")
        collectionView.register(UINib(nibName: "PhoenixSearchResultCollectionViewCell", bundle:nil), forCellWithReuseIdentifier: "PhoenixSearchResultCollectionViewCell")
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell: PhoenixRelatedContentCollectionViewCell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "PhoenixRelatedContentCollectionViewCell",
            for: indexPath
        ) as! PhoenixRelatedContentCollectionViewCell

        cell.lblContentName.isHidden = true

        // Safely access first content
        guard indexPath.item < relatedContentList.count,
              let firstContent = relatedContentList[indexPath.item].contentList.first else {
            // Show default gray state if no content
            cell.imgRelatedContent.image = nil
            cell.imgRelatedContent.backgroundColor = .gray
            cell.lblContentName.isHidden = false
            cell.playIcon.isHidden = true
            cell.freeTag.isHidden = true
            return cell
        }

        // Set label
        cell.lblContentName.text = firstContent.contentName?.safeDisplay ?? ""

        // Show or hide play icon
        let contentLavel = Utility.getContentLevel(structureUuid: firstContent.structureUuid ?? "")

        if (contentLavel == 2 && firstContent.contentAssetType == 2) {
            if (firstContent.contentParentUuid == firstContent.rootParentUuid) &&
                (firstContent.contentUuid != firstContent.contentParentUuid &&
                 firstContent.contentUuid != firstContent.rootParentUuid) {
                cell.playIcon.isHidden = false
            } else {
                cell.playIcon.isHidden = true
            }
        } else if (contentLavel == 3 && firstContent.contentAssetType == 2) {
            if (firstContent.contentParentUuid != firstContent.rootParentUuid) &&
                (firstContent.contentUuid != firstContent.contentParentUuid &&
                 firstContent.contentUuid != firstContent.rootParentUuid) {
                cell.playIcon.isHidden = false
            } else {
                cell.playIcon.isHidden = true
            }
        } else {
            cell.playIcon.isHidden = true
        }
        
        cell.imgRelatedContent.backgroundColor = .gray
        // Poster image handling
        if let posterImage = firstContent.posters?.mobileApps?[0].fileUrl, !posterImage.isEmpty {
            cell.imgRelatedContent.kf.setImage(
                with: URL(string: posterImage),
                placeholder: UIImage(),
                options: nil,
                progressBlock: nil
            ) { image, error, cacheType, imageURL in
                if image == nil || error != nil {
                    cell.imgRelatedContent.backgroundColor = .gray
                    cell.lblContentName.isHidden = false
                } else {
                    cell.imgRelatedContent.contentMode = .scaleAspectFill
                    cell.imgRelatedContent.clipsToBounds = true
                    cell.imgRelatedContent.backgroundColor = .gray
                }
            }
        } else {
            // No poster — show gray background and label
            cell.imgRelatedContent.image = nil
            cell.imgRelatedContent.backgroundColor = .gray
            cell.lblContentName.isHidden = false
        }

        // Free tag handling
        cell.freeTag.isHidden = !(firstContent.isFreeContent ?? false)
        if Target.targetName == Target.ThanthiOne || Target.targetName == Target.SAPPHIRE {
            cell.freeTag.isHidden = true
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return relatedContentList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    
        // Safely access first content
        guard indexPath.item < relatedContentList.count,
              let firstContent = relatedContentList[indexPath.item].contentList.first else {
            return
        }
        
      let contentTypeId = firstContent.contentAssetType
      let is_parent = firstContent.isParent
      let is_episode = ""
      let content_level =  firstContent.contentLevel
      let contentUuid = firstContent.contentUuid
      let allowedLabel = getContentLevel(structureUuid: firstContent.structureUuid ?? "")
      let isPlayList = firstContent.isPlaylist ?? 0
      let contentParentUuid = firstContent.contentParentUuid ?? ""
      let contentRootParentUuid = firstContent.rootParentUuid ?? ""

      if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLabel == 0 ) && isPlayList == 0 {
            //Need to Navigate  Single Video Details page
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.contentType = firstContent.contentAssetType ?? 1
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected
            {
                viewController.appD.isReadyToCast = true
            }
            else{
                viewController.appD.isReadyToCast = false
            }
            viewController.hidesBottomBarWhenPushed = true
          
          if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
              viewController.contentCreatedBy = contentCreatedBy
          }
          if let userType = firstContent.userType, userType != "" {
              viewController.userType = userType
          }
            relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        } else if(contentTypeId == 1 && is_parent == 1) || contentTypeId == 1 && is_parent == 0 && content_level != 0 {
            //Need to navigate Multipart Video details page
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.contentName = firstContent.contentName ?? ""
            viewController.structureUuid = firstContent.structureUuid ?? ""
            viewController.contentParentUuid = firstContent.contentParentUuid ?? ""
            viewController.rootParentUuid = firstContent.rootParentUuid ?? ""
            viewController.path = firstContent.path ?? ""
            viewController.mainParentUuid = firstContent.contentUuid ?? ""
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected
            {
                viewController.appD.isReadyToCast = true
            }
            else{
                viewController.appD.isReadyToCast = false
            }
            viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
            relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        }else if(contentTypeId == 2 && is_parent == 0) && content_level == 0 && isPlayList == 0 {
            //TODO: Need to navigate Audio  details page
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.name = firstContent.contentName ?? ""
            viewController.poster = firstContent.banners?.mobileApps?[0].fileUrl ?? ""
            viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
            relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 1 && allowedLabel == 2 ) && isPlayList == 0 {
          //Need to navigate Multipart Level 2 Video details page
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController

          viewController.permalink = firstContent.contentUuid ?? ""
          viewController.contentName = firstContent.contentName ?? ""
          viewController.structureUuid = firstContent.structureUuid ?? ""
          if (firstContent.contentParentUuid ?? "" == ""){
            viewController.contentParentUuid = firstContent.rootParentUuid ?? ""
          }else{
            viewController.contentParentUuid = firstContent.contentParentUuid ?? ""
          }
          viewController.rootParentUuid = firstContent.rootParentUuid ?? ""
          viewController.path = firstContent.path ?? ""
          viewController.poster = firstContent.banners?.mobileApps?[0].fileUrl ?? ""
          viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
          relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 1 && allowedLabel == 3 ) && isPlayList == 0 {
          //MARK: - Go To Multipart Video Page
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
          viewController.permalink = firstContent.contentUuid ?? ""
          viewController.contentName = firstContent.contentName ?? ""
          viewController.structureUuid = firstContent.structureUuid ?? ""
          viewController.contentParentUuid = firstContent.contentParentUuid ?? ""
          viewController.rootParentUuid = firstContent.rootParentUuid ?? ""
          viewController.path = firstContent.path ?? ""
          viewController.poster = firstContent.banners?.mobileApps?[0].fileUrl ?? ""
          viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
          relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0 {
          //MARK: - Go To Audio Single Part
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
          viewController.permalink = firstContent.contentUuid ?? ""
          viewController.name = firstContent.contentName ?? ""
          viewController.poster = firstContent.posters?.mobileApps?[0].fileUrl
          viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
          relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 2 && allowedLabel == 2) && isPlayList == 0 {
          if (contentParentUuid == contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
            //Play Clid Audio Content
              
              //MARK: Do not play audio if chromecast already connected
              if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                  UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                  return
              }
              
            self.appD.selectedRelatedChildAod = true
            relatedContentDelegate?.handleChildContentClickAudio(content: firstContent)
          } else {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.contentName = firstContent.contentName ?? ""
            viewController.poster = (firstContent.banners?.mobileApps?[0].fileUrl) ?? ""
            viewController.structureUuid = firstContent.structureUuid ?? ""
            viewController.contentParentUuid = firstContent.contentParentUuid ?? ""
            viewController.rootParentUuid = firstContent.rootParentUuid ?? ""
            viewController.path = firstContent.path ?? ""
            if allowedLabel == 3 {
                viewController.isSeason = true
            }
            viewController.hidesBottomBarWhenPushed = true
              
              if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                  viewController.contentCreatedBy = contentCreatedBy
              }
              if let userType = firstContent.userType, userType != "" {
                  viewController.userType = userType
              }
            relatedContentDelegate?.gotoDetailsPage(destination: viewController)
          }
        } else if (contentTypeId == 2 &&  allowedLabel == 3) && isPlayList == 0 {
          //MARK: - Go To Multipart Audio Details
          if (contentParentUuid != contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
            //Play Clid Audio Content
            self.appD.selectedRelatedChildAod = true
            relatedContentDelegate?.handleChildContentClickAudio(content: firstContent)
          } else {
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.contentName = firstContent.contentName ?? ""
            viewController.poster = (firstContent.banners?.mobileApps?[0].fileUrl) ?? ""
            viewController.structureUuid = firstContent.structureUuid ?? ""
            viewController.contentParentUuid = firstContent.contentParentUuid ?? ""
            viewController.rootParentUuid = firstContent.rootParentUuid ?? ""
            viewController.path = firstContent.path ?? ""
            if allowedLabel == 3 {
                viewController.isSeason = true
            }
            viewController.hidesBottomBarWhenPushed = true
              
              if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                  viewController.contentCreatedBy = contentCreatedBy
              }
              if let userType = firstContent.userType, userType != "" {
                  viewController.userType = userType
              }
            relatedContentDelegate?.gotoDetailsPage(destination: viewController)
          }
        }
        else if (contentTypeId == 6 && allowedLabel == 0 && isPlayList == 0){
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
            withIdentifier: Storyboard.PHOENIX_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixDocumentDetailsViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.name = firstContent.contentName ?? ""
            viewController.poster = (firstContent.banners?.mobileApps?[0].fileUrl) ?? ""
        viewController.hidesBottomBarWhenPushed = true
        
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
            viewController.contentCreatedBy = contentCreatedBy
        }
            if let userType = firstContent.userType, userType != "" {
            viewController.userType = userType
        }
        
            self.relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        }else if (contentTypeId == 6 && allowedLabel == 2 && isPlayList == 0) || (contentTypeId == 6 && allowedLabel == 3 && isPlayList == 0){
            let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
            let viewController = storyboard.instantiateViewController(
                withIdentifier: Storyboard.PHOENIX_MULTIPART_DOCUMENT_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartDocumentDetailsViewController
            viewController.permalink = firstContent.contentUuid ?? ""
            viewController.contentName = firstContent.contentName ?? ""
            viewController.structureUuid = firstContent.structureUuid ?? ""
            if allowedLabel == 2, (firstContent.contentParentUuid ?? "" == ""){
                viewController.contentParentUuid = firstContent.rootParentUuid ?? ""
            } else {
                viewController.contentParentUuid = firstContent.contentParentUuid ?? ""
            }
            viewController.rootParentUuid = firstContent.rootParentUuid ?? ""
            viewController.path = firstContent.path ?? ""
            viewController.poster = (firstContent.banners?.mobileApps?[0].fileUrl) ?? ""
            
            if allowedLabel == 2 {
                viewController.mainParentUuid = firstContent.contentUuid ?? ""
            }
            viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
            
            self.relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        }
        //MARK: - Go To Document PlayList
        else if (contentTypeId == 6 && isPlayList == 1) {
        let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(
                withIdentifier: Storyboard.PHOENIX_DOCUMENT_PLAYLIST_VC) as! PhoenixDocumentPlayListViewContoller
        viewController.permalink = firstContent.contentUuid ?? ""
        viewController.contentName = firstContent.contentName ?? ""
        viewController.contentDesc = firstContent.contentDesc ?? ""
        viewController.poster = firstContent.posters?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        self.relatedContentDelegate?.gotoDetailsPage(destination: viewController)
       }
        else if (contentTypeId == 2 && isPlayList == 1) {
          //MARK: - Go To Audio PlayList
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_PLAYLIST_AUDIO_VC) as! PhoenixAudioPlayListViewController
          viewController.permalink = firstContent.contentUuid ?? ""
          viewController.contentName = firstContent.contentName ?? ""
          viewController.contentDesc = firstContent.contentDesc ?? ""
          viewController.poster = firstContent.posters?.mobileApps?[0].fileUrl ?? ""
          viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
          relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        } else if (contentTypeId == 1 && isPlayList == 1){
          //MARK: - Video Play List
          let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_VIDEO_PLAYLIST_VC) as! PhoenixVideoPlaylistViewController
          viewController.permalink = firstContent.contentUuid ?? ""
          viewController.contentName = firstContent.contentName ?? ""
          viewController.contentDesc = firstContent.contentDesc ?? ""
          viewController.poster = firstContent.banners?.mobileApps?[0].fileUrl ?? ""
          viewController.hidesBottomBarWhenPushed = true
            
            if let contentCreatedBy = firstContent.contentCreatedBy, contentCreatedBy != "" {
                viewController.contentCreatedBy = contentCreatedBy
            }
            if let userType = firstContent.userType, userType != "" {
                viewController.userType = userType
            }
          relatedContentDelegate?.gotoDetailsPage(destination: viewController)
        }
      else if (contentTypeId == 7) {
        //MARK: - Channel Content List
        let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsPageViewController, from: .EPG) as! EPGDetailsPageViewController
        viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
        viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      //  viewController.contentDesc = relatedContentList[indexPath.item].contentList[0].contentDesc ?? ""
        viewController.banner = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        relatedContentDelegate?.gotoDetailsPage(destination: viewController)
      }
    }


    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if self.relatedContentList.count > 0 {
            return CellSize.shared.cellSizeRelatedContent ?? CellSize.shared.getPortrateCellSize()
        }
        return .zero
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
       return 7
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
       return 7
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
    
}
