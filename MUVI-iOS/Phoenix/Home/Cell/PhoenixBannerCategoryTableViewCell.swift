//
//  PhoenixBannerCategoryTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 11/06/24.
//  Copyright © 2024 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class PhoenixBannerCategoryTableViewCell: UITableViewCell {

    @IBOutlet weak var collectionView: UICollectionView!
    
    weak var delegateDetailsPage: CellSelectionDelegate?
    
    var currentSection : Int = 0
    
    var sectionData: FeatureContentListModel! {
        didSet {
            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        }
    }
    
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    var activityIndicator : NVActivityIndicatorView!
    
    var selectedCategoryIndex = 0
    
    func fillData(sectionData: FeatureContentListModel) {
        self.sectionData = sectionData
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.clear
        self.collectionView.backgroundColor = UIColor.clear
        self.collectionView.register(UINib(nibName: Storyboard.PHOENIX_BANNER_CATEGORY_COLLECTION_VIEW_CELL, bundle:nil), forCellWithReuseIdentifier:Storyboard.PHOENIX_BANNER_CATEGORY_COLLECTION_VIEW_CELL)
    }
}

extension PhoenixBannerCategoryTableViewCell: UICollectionViewDelegate,
                                     UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard let sectionData,
              let sectionContentList = sectionData.sectionContentList,
              let contentList = sectionContentList.contentList else {
            return 0
        }
        // Hotfix to show max item count
        let countToShow = UIDevice.current.userInterfaceIdiom == .pad ? 10 : 5
        return contentList.count < countToShow ? contentList.count : countToShow
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        return configPhoenixFeatureSectionCell(collectionView, cellForItemAt: indexPath)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        self.appD.multipartUUIDDict.removeAll()
        
        let selectedContent = sectionData.sectionContentList?.contentList?[indexPath.item]

        var navigationData = Navigation.Model(content: selectedContent ?? ContentList())
        navigationData.allowedLevel = getContentLevel(structureUuid: selectedContent?.structureUuid ?? "")

        let ugcType = sectionData.sectionContentList?.contentList?[indexPath.item].ugcType

        if (selectedContent?.contentAssetType == 1 && ugcType == 2 ) {
          delegateDetailsPage?.goToShortsPlayer(contentList: selectedContent ?? ContentList(),sectionId:sectionData.featureSectionUuid ?? "")
            return
        }
      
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
            
            self.openMinisPlayer(for: indexPath)
            return
        }
                
        self.checkAndNavigate(with: navigationData, for: indexPath.item)
        
    }
    
    func checkAndNavigate(with navigationData: Navigation.Model?, for index: Int) {
        
        if let isPlaylist = navigationData?.isPlaylist, isPlaylist == 1 {
            
            self.checkForPlaylistContents(with: navigationData)
            
        } else if navigationData?.contentTypeId == 1 || navigationData?.contentTypeId == 4 || navigationData?.contentTypeId == 8{
            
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
        
        if navigationData?.allowedLevel == 0 { // For Single Part Video
            
            if let viewController = Navigation.shared.singlePartAudioDetailsVC(for: navigationData) as PhoenixAudioDetailsPageViewController? {
                delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        } else if navigationData?.contentUuid != navigationData?.contentParentUuid,
                    navigationData?.contentUuid != navigationData?.rootParentUuid,
                  Navigation.shared.isEndLevelChildToPlay(isParentRoot: navigationData?.contentParentUuid == navigationData?.rootParentUuid,
                                                          with: navigationData?.allowedLevel ?? 0){ // For End Level Audio Contents
            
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
            
        } else { // For Single Part Audio
            
            if let viewController = Navigation.shared.multiPartAudioDetailsVC(for: navigationData) as PhoenixMultipartAudioDetailsViewController? {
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
  
    func checkForChannelContents(with navigationData: Navigation.Model?) {
      if let viewController = Navigation.shared.channelDetailsVC(for: navigationData) as EPGDetailsPageViewController? {
          delegateDetailsPage?.gotoDetailsPage(destination: viewController)
      }
      
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        let isPortrait = CellSize.shared.checkPortrait(imageUrl: sectionData.sectionContentList?.contentList?[0].posters?.mobileApps?[0].fileUrl ?? "")
//        let width = sectionData.cellSize.width
//        let height = sectionData.cellSize.height
        if self.appD.targetName == "Starrrt App"{
            if UIDevice.current.userInterfaceIdiom == .pad {
                return CGSize(width: 234, height:186)
            }
            return CGSize(width: 181, height:150)
        }
//        else if self.appD.targetName == "Dambe Warriors"{
//            if UIDevice.current.userInterfaceIdiom == .pad {
//                return CGSize(width: 234, height:186)
//            }
//            return CGSize(width: 110, height:210)
//        }
        return sectionData.cellSize
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if self.appD.targetName == "Dambe Warriors" {
            return 12
        } else {
            return 7
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        if self.appD.targetName == "Dambe Warriors" {
            return 10
        } else {
            return 7
        }
    }



    //MARK: CollectionView configuration functions

    func configPhoenixFeatureSectionCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> PhoenixBannerCategoryCollectionViewCell{
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_BANNER_CATEGORY_COLLECTION_VIEW_CELL, for: indexPath) as! PhoenixBannerCategoryCollectionViewCell
        collectionView.backgroundColor = UIColor.appbackgroundColor()
        if self.appD.targetName == "Starrrt App"{
            cell.imageBanner.image = UIImage(named: "noimageStarrt")
            cell.imageBanner.contentMode = .scaleAspectFill
        }else{
            cell.imageBanner.backgroundColor = UIColor.gray
        }
        cell.appNameLabel.isHidden = true
        guard let sectionData, let sectionContentList = sectionData.sectionContentList, let contentList = sectionContentList.contentList, indexPath.item < contentList.count
        
        else { return cell }
         
        cell.appNameLabel.text = self.sectionData.sectionContentList?.contentList?[indexPath.item].contentName
        cell.playIcon.isHidden = true
        
        if self.appD.targetName == "Starrrt App" || self.appD.targetName == "Dambe Warriors" || self.appD.targetName == Target.Chilling{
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
        }

        let posterUrl = self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
//        let startUrl = self.sectionData.sectionContentList?.contentList?[0].posters?.mobileApps?[0].fileUrl ?? ""
//        var isPortrait = isPosterPortrait(posterUrl: startUrl)
//        if !isPortrait{
//           // cell.imageBanner.heightAnchor.constraint(equalTo: cell.imageBanner.widthAnchor, multiplier: 0.56).isActive = true
//            cell.bannerAspectRatio.constant = cell.imageBanner.frame.size.width * 0.56
//        }else{
//            cell.bannerAspectRatio.constant = cell.imageBanner.frame.size.width * 1.5
//        }
        if posterUrl == "" {
            cell.imageBanner.image = nil
            
            cell.appNameLabel.isHidden = false
            if self.appD.targetName == "Starrrt App"{
                cell.imageBanner.image = UIImage(named: "noimageStarrt")
                cell.imageBanner.contentMode = .scaleAspectFill
            }else{
                cell.imageBanner.backgroundColor = UIColor.gray
            }
        } else {

            cell.imageBanner.kf.setImage(with: URL(string: self.sectionData.sectionContentList?.contentList?[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: { image, error, cacheType, imageURL in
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
            })

        }
        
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


extension PhoenixBannerCategoryTableViewCell { // MARK: - Page Navigation
    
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



