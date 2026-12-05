//
//  RaidenHomeFeatureSectionTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 26/06/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenHomeFeatureSectionTableViewCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

  @IBOutlet weak var featureSectionCollectionView: UICollectionView!

  weak var delegateDetailsPage: CellSelectionDelegate?
  var currentSection : Int = 0
  var sectionData: FeatureContentListModel!{
      didSet {
          DispatchQueue.main.async {
              self.featureSectionCollectionView.collectionViewLayout.invalidateLayout()
              self.featureSectionCollectionView.reloadData()
          }
      }
  }
  let appD = UIApplication.shared.delegate as! AppDelegate
  var activityIndicator : NVActivityIndicatorView!
  var selectedCategoryIndex = 0

  let homePageViewModel = HomePageViewModel()
  
  func fillData(sectionData: FeatureContentListModel) {
      self.sectionData = sectionData
  }

  private var shouldShowRankNumbers: Bool {
      guard let showRanking = sectionData?.showRanking else {
          return false
      }
      return showRanking
  }

  private let rankedItemSpacing: CGFloat = 35
  private let rankedLeftInset: CGFloat = 35

  override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    self.featureSectionCollectionView.delegate = self
    self.featureSectionCollectionView.dataSource = self
    self.featureSectionCollectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_FEATURE_SECTION_CV_CELL, bundle: nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_FEATURE_SECTION_CV_CELL)
    self.featureSectionCollectionView.backgroundColor = UIColor.clear
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if let section = sectionData
        {
            if let fullData = section.sectionContentList
            {
                if let data = fullData.contentList
                {
                    if data.count > 10 {
                        return 10
                    }else{
                        return (sectionData.sectionContentList?.contentList?.count) ?? 0
                    }
                }else{
                    return 0
                }
            }
            else{
                return 0
            }
        }
        else
        {
            return 0
        }
    }
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    return configRaidenFeatureSectionCell(collectionView, cellForItemAt: indexPath)
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      return sectionData.cellSize
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      if shouldShowRankNumbers {
          return rankedItemSpacing
      }
      return 7
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      if shouldShowRankNumbers {
          return rankedItemSpacing
      }
      return 7
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
      let defaultInset = (collectionViewLayout as? UICollectionViewFlowLayout)?.sectionInset ?? .zero
      guard shouldShowRankNumbers else {
          return defaultInset
      }

      return UIEdgeInsets(top: defaultInset.top,
                          left: rankedLeftInset,
                          bottom: defaultInset.bottom,
                          right: max(defaultInset.right, 20))
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    self.appD.multipartUUIDDict.removeAll()
    let contentTypeId = sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType
    let contentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
    let contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? ""
    let contentRootParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
    let allowedLabel = getContentLevel(structureUuid: sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? "")
    let isPlayList = sectionData.sectionContentList?.contentList?[indexPath.item].isPlaylist ?? 0
    let recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)
    
    let ugcType = sectionData.sectionContentList?.contentList?[indexPath.item].ugcType

    if (contentTypeId == 1 && ugcType == 2 ) {
      let selectedContent = sectionData.sectionContentList?.contentList?[indexPath.item]
      delegateDetailsPage?.goToShortsPlayer(contentList: selectedContent ?? ContentList(),sectionId:sectionData.featureSectionUuid ?? "")
        return
    }
    
    //MARK:  Mini's Feature List
    if sectionData.isMiniFeature == 1 {
      // Do not play minis if chromecast already connected
      if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
          window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_PLAY_THE_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
        
      if self.appD.airplayConnected == true {
          window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
        
      if sectionData.sectionContentList?.contentList?[indexPath.item].videoDetails?.fileUrl == nil || sectionData.sectionContentList?.contentList?[indexPath.item].videoDetails?.fileUrl == "" {
          delegateDetailsPage?.showNoVideoMessage()
          return
      }

      let storyboard = UIStoryboard(name: MinisStoryBoard.MINIS, bundle: Bundle.main)
      let destination = storyboard.instantiateViewController(withIdentifier: MinisStoryBoard.MINI_PLAYER_VIEW_CONTROLLER) as! MiniPlayViewController
      destination.minisList = []
      destination.fromHomeVC = true
      destination.movieUniqueId = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      destination.selectedIndex = indexPath.item
      destination.noscroll = false
      destination.modalPresentationStyle = .fullScreen
      delegateDetailsPage?.gotoMiniPlayerPage(destination: destination)
      return
    }

    //MARK: - Single Part VOD
    if ((contentTypeId == 1 || contentTypeId == 4 || contentTypeId == 8 ) && allowedLabel == 0 ) && isPlayList == 0 {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.name = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)
      viewController.contentType = sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType ?? 1
      
      //Checking Banner and then Posters
      if let banner = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl {
        if banner != "" {
          viewController.poster =  banner
        } else {
          viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        }
      } else {
        viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
      }

      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Multipart VOD ( 2 Level )
    else if (contentTypeId == 1 && allowedLabel == 2 ) && isPlayList == 0 {
      //MARK: - Go To Multipart Video Page
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.structureUuid = sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? ""
      viewController.recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)
      if (sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? "" == ""){
          viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
      }else{
          viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? ""
      }
      viewController.rootParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
      viewController.path = sectionData.sectionContentList?.contentList?[indexPath.item].path ?? ""
      //Checking Banner and then Posters
      if let banner = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl {
        if banner != "" {
          viewController.poster =  banner
        } else {
          viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        }
      } else {
        viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
      }
      viewController.mainParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Multipart VOD ( 3 Level )
    else if (contentTypeId == 1 && allowedLabel == 3 ) && isPlayList == 0 {
      //MARK: - Go To Multipart Video Page
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.structureUuid = sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? ""
      viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? ""
      viewController.rootParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
      viewController.path = sectionData.sectionContentList?.contentList?[indexPath.item].path ?? ""
      viewController.recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)
      
      //Checking Banner and then Posters
      if let banner = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl {
        if banner != "" {
          viewController.poster =  banner
        } else {
          viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
        }
      } else {
        viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
      }
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Single Part AOD
    else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0 && !recentlyWatchedContent{
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.name = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl
      viewController.recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)
      
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
    else if (contentTypeId == 2 && allowedLabel == 0) && isPlayList == 0 && recentlyWatchedContent{
      // Do not play audio if chromecast already connected
      if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
          window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
      
      if self.appD.airplayConnected == true {
          window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
          return
      }
      
      delegateDetailsPage?.handleChildContentClick(index: indexPath.item, section: currentSection)
    }
    //MARK: - Multipart AOD ( 2 Level )
    else if (contentTypeId == 2 && allowedLabel == 2) && isPlayList == 0 {
      //Check For Child Audio Content
      if (contentParentUuid == contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid) {
        
          // Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          if self.appD.airplayConnected == true {
              window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          delegateDetailsPage?.handleChildContentClick(index: indexPath.item, section: currentSection)
      }
      //Go To Multipart AOD VC
      else {
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
        viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
        viewController.poster = (sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
        viewController.structureUuid = sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? ""
        viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? ""
        viewController.rootParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
        viewController.path = sectionData.sectionContentList?.contentList?[indexPath.item].path ?? ""
        viewController.mainParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
        if allowedLabel == 3 {
            viewController.isSeason = true
        }
        viewController.hidesBottomBarWhenPushed = true
        delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
    }
    //MARK: - Multipart AOD ( 3 Level )
    else if (contentTypeId == 2 &&  allowedLabel == 3) && isPlayList == 0 {
      //Check Child Content
      if (contentParentUuid != contentRootParentUuid) && (contentUuid != contentParentUuid && contentUuid != contentRootParentUuid){
          // Do not play audio if chromecast already connected
          if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
              window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          if self.appD.airplayConnected == true {
              window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
              return
          }
          
          delegateDetailsPage?.handleChildContentClick(index: indexPath.item, section: currentSection)
      }
      //Go To Multipart AOD VC
      else {
        //MARK: - Go To Multipart Video Page
        let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
        let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
        viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
        viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
        viewController.structureUuid = sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? ""
        viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? ""
        viewController.rootParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
        viewController.path = sectionData.sectionContentList?.contentList?[indexPath.item].path ?? ""
        viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
        viewController.hidesBottomBarWhenPushed = true
        delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
    }
      else if (contentTypeId == 6 && allowedLabel == 0 && isPlayList == 0 ){
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(
        withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_DOC_VC) as! RaidenSinglePartDocumentViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.name = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.poster = (sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
      viewController.hidesBottomBarWhenPushed = true
      
      if let contentCreatedBy = sectionData.sectionContentList?.contentList?[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
          viewController.contentCreatedBy = contentCreatedBy
      }
      if let userType = sectionData.sectionContentList?.contentList?[indexPath.item].userType, userType != "" {
          viewController.userType = userType
      }
      
          self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
      else if (contentTypeId == 6 && allowedLabel == 2 && isPlayList == 0) || (contentTypeId == 6 && allowedLabel == 3 && isPlayList == 0 ){
          let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(
            withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_DOC_VC) as! RaidenMultiPartDocumentViewController
          viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
          viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
          viewController.structureUuid = sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? ""
          if allowedLabel == 2, (sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? "" == ""){
              viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
          } else {
              viewController.contentParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid ?? ""
          }
          viewController.rootParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid ?? ""
          viewController.path = sectionData.sectionContentList?.contentList?[indexPath.item].path ?? ""
          viewController.poster = (sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl) ?? ""
          
          if allowedLabel == 2 {
              viewController.mainParentUuid = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
          }
          viewController.hidesBottomBarWhenPushed = true
          
          if let contentCreatedBy = sectionData.sectionContentList?.contentList?[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
              viewController.contentCreatedBy = contentCreatedBy
          }
          if let userType = sectionData.sectionContentList?.contentList?[indexPath.item].userType, userType != "" {
              viewController.userType = userType
          }
          
          self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
      //MARK: - Go To Document PlayList
      else if (contentTypeId == 6 && isPlayList == 1) {
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
          let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_DOCUMENT_PLAYLIST_VC) as! RaidenDocumentPlaylistViewController
          viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
          viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
          viewController.contentDesc = sectionData.sectionContentList?.contentList?[indexPath.item].contentDesc ?? ""
          viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
          viewController.hidesBottomBarWhenPushed = true
          delegateDetailsPage?.gotoDetailsPage(destination: viewController)
     }
    //MARK: - Audio Playlist
    else if (contentTypeId == 2 && isPlayList == 1) {
      //MARK: - Go To Audio PlayList
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_AUDIOPLAYLIST_VC) as! RaidenAudioPlaylistViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.contentDesc = sectionData.sectionContentList?.contentList?[indexPath.item].contentDesc ?? ""
      viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
    //MARK: - Video Playlist
    else if (contentTypeId == 1 && isPlayList == 1) {
      //MARK: - Video Play List
      let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_VIDEOPLAYLIST_VC) as! RaidenVideoPlaylistViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
      viewController.contentDesc = sectionData.sectionContentList?.contentList?[indexPath.item].contentDesc ?? ""
      viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
    else if (contentTypeId == 7) {
      //MARK: - Channel Content List
      let viewController = EPGStoryboardManager.instantiateViewController(.EPGDetailsRaidenViewController, from: .EPG) as! EPGDetailsRaidenViewController
      viewController.permalink = sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid ?? ""
      viewController.contentName = sectionData.sectionContentList?.contentList?[indexPath.item].contentName ?? ""
    //  viewController.contentDesc = sectionData.sectionContentList?.contentList?[indexPath.item].contentDesc ?? ""
      viewController.poster = sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
      viewController.banner = sectionData.sectionContentList?.contentList?[indexPath.item].banners?.mobileApps?[0].fileUrl ?? ""
      viewController.recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)
      if let data = self.appD.channelDetails {
          viewController.channelDetails = data
      }
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
    }
  }

  //MARK: CollectionView configuration functions
  func configRaidenFeatureSectionCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> RaidenFeatureSectionCollectionViewCell {
    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_FEATURE_SECTION_CV_CELL, for: indexPath) as! RaidenFeatureSectionCollectionViewCell
      collectionView.backgroundColor = UIColor.appbackgroundColor()
      cell.recentlyWatchedSection = self.sectionData.isRecentWatchSection ?? false
      cell.contentList = self.sectionData.sectionContentList?.contentList?[indexPath.item]
      cell.configureRank(indexPath.item + 1, isVisible: shouldShowRankNumbers)
    
      cell.imageBanner.backgroundColor = UIColor.gray
      cell.appNameLabel.isHidden = true
      cell.appNameLabel.text = self.sectionData.sectionContentList?.contentList?[indexPath.item].contentName
      cell.playIcon.isHidden = true

      cell.contentPartnerView.isHidden = true
      cell.alternativeContentPartnerView.isHidden = true

      cell.noOfViews.isHidden = true
     

      let allowedLabel = getContentLevel(structureUuid: self.sectionData.sectionContentList?.contentList?[indexPath.item].structureUuid ?? "")
      if (allowedLabel == 3 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType == 2) {
        if (self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid != self.sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid) && (self.sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid != self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid != self.sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid){
            cell.playIcon.isHidden = false
        } else {
          cell.playIcon.isHidden = true
        }
      }
      else if (allowedLabel == 2 && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentAssetType == 2 ){
        if (self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid == self.sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid) && (self.sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid != self.sectionData.sectionContentList?.contentList?[indexPath.item].contentParentUuid && self.sectionData.sectionContentList?.contentList?[indexPath.item].contentUuid != self.sectionData.sectionContentList?.contentList?[indexPath.item].rootParentUuid){
          cell.playIcon.isHidden = false
        } else {
          cell.playIcon.isHidden = true
        }
      }
      if self.sectionData.isRecentWatchSection ?? false{
        cell.playIcon.isHidden = true
      }

      let posterUrl = self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl?.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""

      if posterUrl == "" {
          cell.imageBanner.image = nil
          cell.imageBanner.backgroundColor = UIColor.gray
          cell.appNameLabel.isHidden = false
        if self.sectionData.isRecentWatchSection ?? false{
          cell.appNameLabel.isHidden = true
        }
      } else {

          cell.imageBanner.kf.setImage(with: URL(string: self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
              if let error = error {

                  print("Error: \(error)")
                  cell.imageBanner.backgroundColor = UIColor.gray
                  cell.appNameLabel.isHidden = false
              }else  if image == nil {

                  cell.imageBanner.backgroundColor = UIColor.gray
                  cell.appNameLabel.isHidden = false

              }
              else  if image != nil {
                //  print("posterUrllllll inside \(indexPath.item) \(posterUrl) ")
                  cell.appNameLabel.isHidden = true
                  // cell.appIconImageView.contentMode = .scaleAspectFit
                  if self.appD.targetName == Target.BritAsiaTV {
                      cell.imageBanner.contentMode = .scaleToFill
                  } else {
                      cell.imageBanner.contentMode = .scaleAspectFill
                  }
                  cell.imageBanner.backgroundColor = UIColor.clear

              }
            if self.sectionData.isRecentWatchSection ?? false{
              cell.appNameLabel.isHidden = true
            }
          })

      }
    
    
  /*  if self.sectionData.featureCriteriaUuid == self.homePageViewModel.recentWatchFeatureSectionId{
      cell.recentWatchContentName.isHidden = false
      cell.recentWatchContentDuration.isHidden = false
      cell.playedProgressView.isHidden = false
      cell.recentWatchPlayIcon.isHidden = false
      cell.appNameLabel.isHidden = true
      cell.playIcon.isHidden = true
      
      let progress = Double(self.sectionData.sectionContentList?.contentList?[indexPath.item].watchPercentage ?? 0)/100

      cell.playedProgressView.progress = Float(progress)
      cell.recentWatchContentName.text = homePageViewModel.formatContentName(contentList: self.sectionData.sectionContentList?.contentList?[indexPath.item])
      
      let (hours,min,sec) = homePageViewModel.calculateLeftDuration(contentList: self.sectionData.sectionContentList?.contentList?[indexPath.item])
      if hours > 0 {
        cell.recentWatchContentDuration.text = "\(hours)h \(min)m left"
        } else if min > 0{
          cell.recentWatchContentDuration.text = "\(min)m left"
        }else if sec > 0{
          cell.recentWatchContentDuration.text = "1m left"
        }else{
          cell.recentWatchContentDuration.text = ""
        }
    }else{
      cell.recentWatchContentName.isHidden = true
      cell.recentWatchContentDuration.isHidden = true
      cell.recentWatchPlayIcon.isHidden = true
      cell.playedProgressView.isHidden = true
    }*/
      
      cell.freeTag.isHidden = self.sectionData.sectionContentList?.contentList?[indexPath.item].isFreeContent ?? false ? false : true
      if Target.targetName == Target.ThanthiOne || Target.targetName == Target.SAPPHIRE {
          cell.freeTag.isHidden = true
      }
      return cell
  }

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

  @objc func partnerViewTapped(_ sender:UITapGestureRecognizer){
      let index = sender.view?.tag
      let storyboard = UIStoryboard(name: Storyboard.PHOENIX_CONTENT_PARTNER, bundle: Bundle.main)
      let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_PARTNER_DETAILSPAGE_VIEWCONTROLLER) as! PartnerDetailsPageViewController
      let contentPartner =  self.appD.partnerDetailArr.filter{$0.userUuid == self.sectionData.sectionContentList?.contentList?[index!].contentCreatedBy}
      if contentPartner.count > 0{
          viewController.contentPartner = contentPartner[0]
      }
      viewController.hidesBottomBarWhenPushed = true
      delegateDetailsPage?.gotoDetailsPage(destination: viewController)
  }

}
