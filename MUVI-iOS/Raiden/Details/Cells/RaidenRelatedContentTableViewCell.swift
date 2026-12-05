//
//  RaidenRelatedContentTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 04/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenRelatedContentTableViewCell: UITableViewCell , UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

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
        // Initialization code
      self.backgroundColor = UIColor.clear
      self.collectionView.backgroundColor = UIColor.clear
      self.collectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_RELATED_CONTENT_CV_CELL, bundle:nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_CV_CELL)
    }
  func numberOfSections(in collectionView: UICollectionView) -> Int {
    return 1
  }
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return relatedContentList.count
  }
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    let cell: RaidenRelatedContentCollectionViewCell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_RELATED_CONTENT_CV_CELL, for: indexPath) as! RaidenRelatedContentCollectionViewCell
    cell.lblContentName.isHidden = true
    cell.lblContentName.text = self.relatedContentList[indexPath.item].contentList[0].contentName ?? ""
    let contentLavel = Utility.getContentLevel(structureUuid: self.relatedContentList[indexPath.item].contentList[0].structureUuid ?? "")
    let contentList = self.relatedContentList[indexPath.item].contentList[0]
    if (contentLavel == 2 && contentList.contentAssetType == 2) {
      if (contentList.contentParentUuid == contentList.rootParentUuid) && (contentList.contentUuid != contentList.contentParentUuid &&  contentList.contentUuid != contentList.rootParentUuid) {
        cell.playIcon.isHidden = false
      } else {
        cell.playIcon.isHidden = true
      }
    } else if (contentLavel == 3 && contentList.contentAssetType == 2) {
      if (contentList.contentParentUuid != contentList.rootParentUuid) && (contentList.contentUuid != contentList.contentParentUuid &&  contentList.contentUuid != contentList.rootParentUuid) {
        cell.playIcon.isHidden = false
      } else {
        cell.playIcon.isHidden = true
      }
    } else {
      cell.playIcon.isHidden = true
    }
  /*
    if (contentLavel == 3 || contentLavel == 2) && (contentList.contentAssetType == 2) && ((contentList.contentUuid ?? "" != contentList.contentParentUuid ?? "") && (contentList.contentUuid ?? "" != contentList.rootParentUuid ?? "") ){
        cell.playIcon.isHidden = false
    }else{
        cell.playIcon.isHidden = true
    }
   if self.relatedContentList[indexPath.item].contentList[0].isParent == 0 && self.relatedContentList[indexPath.item].contentList[0].contentParentUuid != nil && self.relatedContentList[indexPath.item].contentList[0].contentAssetType == 2{
       cell.playIcon.isHidden = false
   } else {
       cell.playIcon.isHidden = true
   }
   */
    if let posterImage = self.relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl, posterImage != "" {
        cell.imgRelatedContent.kf.setImage(with: URL(string:posterImage), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in

            if let error = error {

                print("Error: \(error)")
                cell.imgRelatedContent.backgroundColor = UIColor.gray
                cell.lblContentName.isHidden = false
            }else  if image == nil {

                cell.imgRelatedContent.backgroundColor = UIColor.gray
                cell.lblContentName.isHidden = false
            } else {
                cell.imgRelatedContent.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
                cell.imgRelatedContent.contentMode = .scaleAspectFill
                cell.imgRelatedContent.backgroundColor = UIColor.gray
            }
        })
    } else {
        cell.imgRelatedContent.kf.setImage(with: URL(string: ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in

            cell.imgRelatedContent.autoresizingMask = [UIView.AutoresizingMask.flexibleBottomMargin, UIView.AutoresizingMask.flexibleHeight, UIView.AutoresizingMask.flexibleRightMargin, UIView.AutoresizingMask.flexibleLeftMargin, UIView.AutoresizingMask.flexibleTopMargin, UIView.AutoresizingMask.flexibleWidth]
            cell.imgRelatedContent.contentMode = .scaleAspectFill
            cell.imgRelatedContent.clipsToBounds = true
            cell.imgRelatedContent.backgroundColor = UIColor.gray
            cell.lblContentName.isHidden = false
        })
    }
      cell.freeTag.isHidden = self.relatedContentList[indexPath.item].contentList[0].isFreeContent ?? false ? false : true
      if Target.targetName == Target.ThanthiOne || Target.targetName == Target.SAPPHIRE {
          cell.freeTag.isHidden = true
      }
    return cell
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      if self.relatedContentList.count > 0 {
 //         if self.relatedContentList[0].contentList[0].posters?.mobileApps?[0].fileUrl == "" {
              return CellSize.shared.getLandscapeCellSize()
//          } else {
//              if let cellSize = CellSize.shared.cellSizeRelatedContent{
//                  let width = cellSize.width
//                  let height = cellSize.height
//                  return CGSize(width: width, height: height)
//              }else{
//                  let cellSize = MuviTemplate.shared.activeTemplate == .Raiden
//                  ? CellSize.shared.getLandscapeCellSize()
//                  : CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:  self.relatedContentList[0].contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
//                  let width = cellSize.width
//                  let height = cellSize.height
//                  return CGSize(width: width, height: height)
//              }
//          }
      }
      return .zero
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    let contentTypeId = self.relatedContentList[indexPath.item].contentList[0].contentAssetType
    let is_parent = self.relatedContentList[indexPath.item].contentList[0].isParent
    let is_episode = ""
    let content_level = self.relatedContentList[indexPath.item].contentList[0].contentLevel
    let contentUuid = self.relatedContentList[indexPath.item].contentList[0].contentUuid
    let allowedLabel = getContentLevel(structureUuid: self.relatedContentList[indexPath.item].contentList[0].structureUuid ?? "")
    let isPlayList = self.relatedContentList[indexPath.item].contentList[0].isPlaylist ?? 0
    let contentParentUuid = self.relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? ""
    let contentRootParentUuid = self.relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""

    if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8) && allowedLabel == 0 ) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.name = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.contentType = relatedContentList[indexPath.item].contentList[0].contentAssetType ?? 1
      
      //Checking Banner and then Posters
      if let banner = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl {
        if banner != "" {
          viewController.poster =  banner
        } else {
          viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
        }
      } else {
        viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
      }

      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Multipart VOD ( 2 Level )
    else if (contentTypeId == 1 && allowedLabel == 2 ) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.structureUuid = relatedContentList[indexPath.item].contentList[0].structureUuid ?? ""
      if (relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? "" == ""){
          viewController.contentParentUuid = relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
      }else{
          viewController.contentParentUuid = relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? ""
      }
      viewController.rootParentUuid = relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
      viewController.path = relatedContentList[indexPath.item].contentList[0].path ?? ""
      //Checking Banner and then Posters
      if let banner = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl {
        if banner != "" {
          viewController.poster =  banner
        } else {
          viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
        }
      } else {
        viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
      }

      viewController.mainParentUuid = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Multipart VOD ( 3 Level )
    else if (contentTypeId == 1 && allowedLabel == 3 ) && isPlayList == 0 {
      //MARK: - Go To Multipart Video Page
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.structureUuid = relatedContentList[indexPath.item].contentList[0].structureUuid ?? ""
      viewController.contentParentUuid = relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? ""
      viewController.rootParentUuid = relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
      viewController.path = relatedContentList[indexPath.item].contentList[0].path ?? ""
      //Checking Banner and then Posters
      if let banner = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl {
        if banner != "" {
          viewController.poster =  banner
        } else {
          viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
        }
      } else {
        viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
      }
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }

    //MARK: - Single Part AOD
    else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.name = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Multipart AOD ( 2 Level )
    else if (contentTypeId == 2 && allowedLabel == 2) && isPlayList == 0 {
      //Check For Child Audio Content
      if (contentParentUuid == contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid) {
          // Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
        //Play Clid Audio Content
        self.appD.selectedRelatedChildAod = true
        relatedContentDelegate?.handleChildContentClickAudio(content: relatedContentList[indexPath.item].contentList[0])
      } else {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
        viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
        viewController.poster = (relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl) ?? ""
        viewController.structureUuid = relatedContentList[indexPath.item].contentList[0].structureUuid ?? ""
        viewController.contentParentUuid = relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? ""
        viewController.rootParentUuid = relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
        viewController.path = relatedContentList[indexPath.item].contentList[0].path ?? ""
        viewController.mainParentUuid = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
        if allowedLabel == 3 {
            viewController.isSeason = true
        }
        viewController.hidesBottomBarWhenPushed = true
        relatedContentDelegate?.gotoDetailsPage(destination: viewController)
      }
    }

    //MARK: - Multipart AOD ( 3 Level )
    else if (contentTypeId == 2 &&  allowedLabel == 3) && isPlayList == 0 {
      //Check Child Content
      if (contentParentUuid != contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
          // Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              UIApplication.shared.keyWindow?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
        //Play Clid Audio Content
        self.appD.selectedRelatedChildAod = true
        relatedContentDelegate?.handleChildContentClickAudio(content: relatedContentList[indexPath.item].contentList[0])
      }
      //Go To Multipart AOD VC
      else {
        //MARK: - Go To Multipart Video Page
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
        viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
        viewController.structureUuid = relatedContentList[indexPath.item].contentList[0].structureUuid ?? ""
        viewController.contentParentUuid = relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? ""
        viewController.rootParentUuid = relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
        viewController.path = relatedContentList[indexPath.item].contentList[0].path ?? ""
        viewController.poster = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        relatedContentDelegate?.gotoDetailsPage(destination: viewController)
      }
    }
      //MARK: DOCUMENT SINGLE PART
      else if (contentTypeId == 6 && allowedLabel == 0 && isPlayList == 0){
          let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(
        withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_DOC_VC) as! RaidenSinglePartDocumentViewController
          viewController.permalink = self.relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
          viewController.name = self.relatedContentList[indexPath.item].contentList[0].contentName ?? ""
          viewController.poster = (self.relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl) ?? ""
      viewController.hidesBottomBarWhenPushed = true
      
          if let contentCreatedBy = self.relatedContentList[indexPath.item].contentList[0].contentCreatedBy, contentCreatedBy != "" {
          viewController.contentCreatedBy = contentCreatedBy
      }
          if let userType = self.relatedContentList[indexPath.item].contentList[0].userType, userType != "" {
          viewController.userType = userType
      }
      
          self.relatedContentDelegate?.gotoDetailsPage(destination: viewController)
      }
      //MARK: DOCUMENT MULTI PART
      else if (contentTypeId == 6 && allowedLabel == 2 && isPlayList == 0) || (contentTypeId == 6 && allowedLabel == 3 && isPlayList == 0){
          let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_DOC_VC) as! RaidenMultiPartDocumentViewController
          viewController.permalink = self.relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
          viewController.contentName = self.relatedContentList[indexPath.item].contentList[0].contentName ?? ""
          viewController.structureUuid = self.relatedContentList[indexPath.item].contentList[0].structureUuid ?? ""
          if allowedLabel == 2, (self.relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? "" == ""){
              viewController.contentParentUuid = self.relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
          } else {
              viewController.contentParentUuid = self.relatedContentList[indexPath.item].contentList[0].contentParentUuid ?? ""
          }
          viewController.rootParentUuid = self.relatedContentList[indexPath.item].contentList[0].rootParentUuid ?? ""
          viewController.path = self.relatedContentList[indexPath.item].contentList[0].path ?? ""
          viewController.poster = (self.relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl) ?? ""
          
          if allowedLabel == 2 {
              viewController.mainParentUuid = self.relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
          }
          viewController.hidesBottomBarWhenPushed = true
          
          if let contentCreatedBy = self.relatedContentList[indexPath.item].contentList[0].contentCreatedBy, contentCreatedBy != "" {
              viewController.contentCreatedBy = contentCreatedBy
          }
          if let userType = self.relatedContentList[indexPath.item].contentList[0].userType, userType != "" {
              viewController.userType = userType
          }
          
          self.relatedContentDelegate?.gotoDetailsPage(destination: viewController)
      }
      //MARK: - Go To Document PlayList
      else if (contentTypeId == 6 && isPlayList == 1) {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_DOCUMENT_PLAYLIST_VC) as! RaidenDocumentPlaylistViewController
      viewController.permalink = self.relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.contentName = self.relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.contentDesc = relatedContentList[indexPath.item].contentList[0].contentDesc ?? ""
      viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
     }
    //MARK: - Audio Playlist
    else if (contentTypeId == 2 && isPlayList == 1) {
      //MARK: - Go To Audio PlayList
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_AUDIOPLAYLIST_VC) as! RaidenAudioPlaylistViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.contentDesc = relatedContentList[indexPath.item].contentList[0].contentDesc ?? ""
      viewController.poster = relatedContentList[indexPath.item].contentList[0].posters?.mobileApps?[0].fileUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Video Playlist
    else if (contentTypeId == 1 && isPlayList == 1) {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIDEOPLAYLIST_VC) as! RaidenVideoPlaylistViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
      viewController.contentDesc = relatedContentList[indexPath.item].contentList[0].contentDesc ?? ""
      viewController.poster = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }
    else if (contentTypeId == 7) {
      //MARK: - Channel Content List
      let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
      viewController.permalink = relatedContentList[indexPath.item].contentList[0].contentUuid ?? ""
      viewController.contentName = relatedContentList[indexPath.item].contentList[0].contentName ?? ""
    //  viewController.contentDesc = relatedContentList[indexPath.item].contentList[0].contentDesc ?? ""
      viewController.poster = relatedContentList[indexPath.item].contentList[0].banners?.mobileApps?[0].fileUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      relatedContentDelegate?.gotoDetailsPage(destination: viewController)
    }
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
