//
//  PhoenixFeatureSectionCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 15/09/22.
//  Copyright  ©2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixFeatureSectionCell: UITableViewCell {

    @IBOutlet weak var collectionView: UICollectionView!
    
    weak var delegateDetailsPage: CellSelectionDelegate?
    
    var currentSection : Int = 0
    
    var sectionData: FeatureContentListModel! {
        didSet {
            DispatchQueue.main.async {
                self.collectionView.collectionViewLayout.invalidateLayout()
                self.collectionView.reloadData()
            }
        }
    }
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var activityIndicator : NVActivityIndicatorView!
    
    var selectedCategoryIndex = 0
  
    let homePageViewModel = HomePageViewModel()
  
    var fromShorts = false
    
    func fillData(sectionData: FeatureContentListModel) {
        self.sectionData = sectionData
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        sectionData = nil
        collectionView.setContentOffset(.zero, animated: false)
    }

    override func awakeFromNib() {
      super.awakeFromNib()
      
      self.collectionView.register(UINib(nibName: Storyboard.PHOENIX_FEATURE_SECTION_COLLECTION_VIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_FEATURE_SECTION_COLLECTION_VIEW_CELL)
      
      self.collectionView.delegate = self
      self.collectionView.dataSource = self
      
    }
  
    private var shouldShowRankNumbers: Bool {
        guard let showRanking = sectionData?.showRanking else {
            return false
        }
        return showRanking
    }

    private let rankedItemSpacing: CGFloat = 35
    private let rankedLeftInset: CGFloat = 35

}

extension PhoenixFeatureSectionCell: UICollectionViewDelegate,
                                     UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard let sectionData,
              let sectionContentList = sectionData.sectionContentList,
              let contentList = sectionContentList.contentList else {
            return 0
        }
        return min(contentList.count, 10)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        return configPhoenixFeatureSectionCell(collectionView, cellForItemAt: indexPath)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        self.appD.multipartUUIDDict.removeAll()
        
        let selectedContent = sectionData.sectionContentList?.contentList?[indexPath.item]

        var navigationData = Navigation.Model(content: selectedContent ?? ContentList())
        navigationData.allowedLevel = getContentLevel(structureUuid: selectedContent?.structureUuid ?? "")
      
        navigationData.recentlyWatchedContent = (sectionData.featureCriteriaUuid == homePageViewModel.recentWatchFeatureSectionId)

        //MARK:  Selected content is from mini feature list
        if sectionData.isMiniFeature == 1 {
            //MARK: Do not play minis if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_TO_PLAY_THE_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            if self.appD.airplayConnected == true {
                window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
          self.openShortsPlayer(contentList: selectedContent ?? ContentList(),sectionId:sectionData.featureSectionUuid ?? "")
           // self.openMinisPlayer(for: indexPath)
            return
        }
                
        self.checkAndNavigate(with: navigationData, for: indexPath.item)
        
    }
  
  
   func openShortsPlayer(contentList :ContentList,sectionId:String){
        delegateDetailsPage?.goToShortsPlayer(contentList :contentList,sectionId:sectionId)
      }
    
    func checkAndNavigate(with navigationData: Navigation.Model?, for index: Int) {
        
        if let isPlaylist = navigationData?.isPlaylist, isPlaylist == 1 {
            
            self.checkForPlaylistContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 1 || navigationData?.contentTypeId == 4 || navigationData?.contentTypeId == 8 {
            
            self.checkForVideoContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 2 {
            
            self.checkForAudioContents(with: navigationData, for: index)
        }else if navigationData?.contentTypeId == 6 {
            
            self.checkForDocumentContents(with: navigationData)
        }
        else if navigationData?.contentTypeId == 7 {
          self.checkForChannelContents(with: navigationData)
      }
    }
    
    func checkForPlaylistContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.contentTypeId == 1 { // For Video Playlist
            
            if let viewController = Navigation.shared.videoPlaylistVC(for: navigationData) as PhoenixVideoPlaylistViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.contentTypeId == 2 { // For Audio Playlist
            
            if let viewController = Navigation.shared.audioPlaylistVC(for: navigationData) as PhoenixAudioPlayListViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        }else if navigationData?.contentTypeId == 6 { // For Document Playlist
            
            if let viewController = Navigation.shared.documentPlaylistVC(for: navigationData) as PhoenixDocumentPlayListViewContoller? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        }
        
    }
    
    func checkForDocumentContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Document
            
            if let viewController = Navigation.shared.documentDetailsVC(for: navigationData) as PhoenixDocumentDetailsViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multipartDocumentDetailsVC(for: navigationData) as PhoenixMultipartDocumentDetailsViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        }
        
    }

    
    func checkForVideoContents(with navigationData: Navigation.Model?) {
        
        if navigationData?.allowedLevel == 0 { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartVideoDetailsVC(for: navigationData) as PhoenixDetailsPageViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.allowedLevel == 2 || navigationData?.allowedLevel == 3 { // For Multi Part Video
            
            if let viewController = Navigation.shared.multiPartVideoDetailsVC(for: navigationData) as PhoenixMultipartDetailsViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        }
        
    }
    
    func checkForAudioContents(with navigationData: Navigation.Model?, for index: Int) {
        
      if navigationData?.allowedLevel == 0 && !(navigationData?.recentlyWatchedContent ?? true){ // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        } else if (navigationData?.contentUuid != navigationData?.contentParentUuid &&
                    navigationData?.contentUuid != navigationData?.rootParentUuid &&
                  Navigation.shared.isEndLevelChildToPlay(isParentRoot: navigationData?.contentParentUuid == navigationData?.rootParentUuid,
                                                          with: navigationData?.allowedLevel ?? 0)) || (navigationData?.recentlyWatchedContent ?? false){ // For End Level Audio Contents
            
            //MARK: Do not play audio if chromecast already connected
            if GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected {
                window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_CHROMECAST_BEFORE_PLAYING_THE_AUDIO_CONTENT), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            if self.appD.airplayConnected == true {
                window?.makeToast(message: LanguageTranslation.shared.getLangString(key: LanguageKey.PLEASE_DISCONNECT_THE_AIRPLAY_TO_CONTINUE), backgroundColor: nil, messageColor: UIColor.toast_message_Color())
                return
            }
            
            delegateDetailsPage?.handleChildContentClick(index: index, section: currentSection)
            
        } else { // For Multi Part Audio
            
            if let viewController = Navigation.shared.multiPartAudioDetailsVC(for: navigationData) as PhoenixMultipartAudioDetailsViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        }
        
    }
  
    func checkForChannelContents(with navigationData: Navigation.Model?) {
        if let viewController = Navigation.shared.channelDetailsVC(for: navigationData) as EPGDetailsPageViewController? {
            delegateDetailsPage?.gotoDetailsPage(destination: viewController)
        }
        
    }
  
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if self.appD.targetName == "Starrrt App"{
            if UIDevice.current.userInterfaceIdiom == .pad {
                return CGSize(width: 234, height:186)
            }
            return CGSize(width: 181, height:150)
        }
        return sectionData.cellSize
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if shouldShowRankNumbers {
            return rankedItemSpacing
        }
        if self.appD.targetName == "Dambe Warriors" {
            return 12 
        } else {
            return 7
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        if shouldShowRankNumbers {
            return rankedItemSpacing
        }
        if self.appD.targetName == "Dambe Warriors" {
            return 10
        } else {
            return 7
        }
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



    //MARK: CollectionView configuration functions

    func configPhoenixFeatureSectionCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> PhoenixFeatureSectionCollectionViewCell{
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_FEATURE_SECTION_COLLECTION_VIEW_CELL, for: indexPath) as! PhoenixFeatureSectionCollectionViewCell
        collectionView.backgroundColor = UIColor.appbackgroundColor()
      
      cell.fromShorts = self.fromShorts
      cell.recentlyWatchedSection = self.sectionData.isRecentWatchSection ?? false
      cell.contentList = self.sectionData.sectionContentList?.contentList?[indexPath.item]
      cell.configureRank(indexPath.item + 1, isVisible: shouldShowRankNumbers)
      
        if self.appD.targetName == "Starrrt App"{
            cell.imageBanner.image = UIImage(named: "noimageStarrt")
            cell.imageBanner.contentMode = .scaleAspectFill
        }else{
            cell.imageBanner.backgroundColor = UIColor.gray
        }
        cell.appNameLabel.isHidden = true
        cell.freeTag.isHidden = true
        guard let sectionData, let sectionContentList = sectionData.sectionContentList, let contentList = sectionContentList.contentList, indexPath.item < contentList.count
        
        else { return cell }
         
        cell.appNameLabel.text = self.sectionData.sectionContentList?.contentList?[indexPath.item].contentName
        cell.playIcon.isHidden = true
        cell.freeTag.isHidden = !(self.sectionData.sectionContentList?.contentList?[indexPath.item].isFreeContent ?? false)
        if Target.targetName == Target.ThanthiOne || Target.targetName == Target.SAPPHIRE {
            cell.freeTag.isHidden = true
        }

     
        
        if self.appD.targetName == "Starrrt App" || self.appD.targetName == "Dambe Warriors" || self.appD.targetName == Target.BlossAfrica || self.appD.targetName == Target.Chilling{
            cell.appNameLabelButtom.isHidden = false
        }
        else{
            cell.appNameLabelButtom.isHidden = true
        }
        cell.appNameLabelButtom.text = self.sectionData.sectionContentList?.contentList?[indexPath.item].contentName
        cell.appNameLabelButtom.textColor = UIColor.textColor()
        cell.appNameLabelButtom.font = UIFont.lblNormal()
  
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
        }else if self.sectionData.isRecentWatchSection ?? false{
          cell.playIcon.isHidden = false
        }
        else {
          cell.playIcon.isHidden = true
        }

        let posterUrl = self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""

        if posterUrl == "" {
            cell.imageBanner.image = nil
            
            cell.appNameLabel.isHidden = false
            if self.appD.targetName == "Starrrt App"{
                cell.imageBanner.image = UIImage(named: "noimageStarrt")
                cell.imageBanner.contentMode = .scaleAspectFill
            }else{
                cell.imageBanner.backgroundColor = UIColor.gray
            }
          if self.sectionData.isRecentWatchSection ?? false{
            cell.appNameLabel.isHidden = true
          }
        } else {

            cell.imageBanner.kf.setImage(with: URL(string: self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl?.addingPercentEncoding(withAllowedCharacters: .urlFragmentAllowed) ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
                if let error = error {

                    print("Error: \(error)")
                    
                    cell.appNameLabel.isHidden = false
                    if self.appD.targetName == "Starrrt App"{
                        cell.imageBanner.image = UIImage(named: "noimageStarrt")
                        cell.imageBanner.contentMode = .scaleAspectFill
                    }else{
                        cell.imageBanner.backgroundColor = UIColor.gray
                    }
                }else  if image == nil {

                    
                    cell.appNameLabel.isHidden = false
                    if self.appD.targetName == "Starrrt App"{
                        cell.imageBanner.image = UIImage(named: "noimageStarrt")
                        cell.imageBanner.contentMode = .scaleAspectFill
                    }else{
                        cell.imageBanner.backgroundColor = UIColor.gray
                    }

                }
                else  if image != nil {
                  //  print("posterUrllllll inside \(indexPath.item) \(posterUrl) ")
                    cell.appNameLabel.isHidden = true
                    // cell.appIconImageView.contentMode = .scaleAspectFit
                    cell.imageBanner.contentMode = .scaleAspectFill
                    cell.imageBanner.backgroundColor = UIColor.clear

                }
              if self.sectionData.isRecentWatchSection ?? false{
                cell.appNameLabel.isHidden = true
              }
            })

        }
      
      
    /*  if isRecentWatchSection{
        cell.recentWatchContentName.isHidden = false
        cell.recentWatchContentDuration.isHidden = false
        cell.playedProgress.isHidden = false
        cell.playIcon.isHidden = false
        cell.appNameLabel.isHidden = true
       
        let progress = Double(self.sectionData.sectionContentList?.contentList?[indexPath.item].watchPercentage ?? 0)/100

        cell.playedProgress.progress = Float(progress)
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
        cell.playedProgress.isHidden = true
      }*/
        
        return cell
    }

    
//    func fillData(sectionData: FeatureContentListModel,collectionView:UICollectionView) {
//        self.sectionData = sectionData
//        collectionView.reloadData()
//    }
    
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


extension PhoenixFeatureSectionCell { // MARK: - Page Navigation
    
    func openMinisPlayer(for indexPath: IndexPath) {
        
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
        
    }
    
}
