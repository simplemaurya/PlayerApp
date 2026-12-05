//
//  ContentPartnerMinisTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 28/04/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class ContentPartnerMinisTableViewCell: UITableViewCell {

    @IBOutlet weak var collectionViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var collectionView: UICollectionView!
    let appD = UIApplication.shared.delegate as! AppDelegate
    
    weak var delegateDetailsPage: CellSelectionDelegate?
    
    var contentList: [ContentList]!{
        didSet {
            self.collectionView.reloadData()
            let height = collectionView.collectionViewLayout.collectionViewContentSize.height
            collectionViewHeightConst.constant = height
            self.layoutIfNeeded()
        }
    }
        
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collectionView.backgroundColor = .appbackgroundColor()
      //  collectionView.frame = self.bounds
        
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}

extension ContentPartnerMinisTableViewCell:UICollectionViewDelegate,UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (self.contentList ?? [ContentList]()).count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_PARTNER_COLLECTIONVIEW_CELL, for: indexPath) as? PartnerMinisCollectionViewCell else {
            return UICollectionViewCell()
        }
        cell.layer.cornerRadius = 4.0
        cell.clipsToBounds = true
        cell.layer.masksToBounds = true
        cell.contentList = self.contentList[indexPath.item]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let contentTypeId = self.contentList[indexPath.item].contentAssetType
        let is_parent = self.contentList[indexPath.item].isParent
        let is_episode = ""
        let content_level = self.contentList[indexPath.item].contentLevel
        let contentUuid = self.contentList[indexPath.item].contentUuid
        let template = MuviTemplate.shared.activeTemplate
        
        // Single part vod
        if (contentTypeId == 1 && is_parent == 0 && content_level == 0) {
            if template == .Phoenix {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixDetailsPageViewController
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
            }
            else if template == .Raiden {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_VOD_VC) as! RaidenSinglePartVideoViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.name = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                viewController.hidesBottomBarWhenPushed = true
                
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.videoData?.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.videoData?.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        } 
        
        // Multi part vod
        else if (contentTypeId == 1 && is_parent == 1) || contentTypeId == 1 && is_parent == 0 && content_level != 0 {
            if template == .Phoenix {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_PAGE_VIEW_CONTROLLER) as! PhoenixMultipartDetailsViewController
                destination.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                destination.contentName = self.contentList[indexPath.item].contentName ?? ""
                destination.structureUuid = self.contentList[indexPath.item].structureUuid
                destination.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
                destination.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
                destination.path = self.contentList[indexPath.item].path ?? ""
                destination.allowedLevel = self.contentList[indexPath.item].contentLevel ?? 0
                destination.mainParentUuid = self.contentList[indexPath.item].contentUuid ?? ""
                if is_parent == 0{
                    destination.isEpisode = true
                }else{
                    destination.isEpisode = false
                }
                
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    destination.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    destination.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: destination)
            }
            else if template == .Raiden {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let destination = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_VOD_VC) as! RaidenMultipartVideoViewController
                destination.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                destination.contentName = self.contentList[indexPath.item].contentName ?? ""
                destination.structureUuid = self.contentList[indexPath.item].structureUuid
                destination.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
                destination.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
                destination.path = self.contentList[indexPath.item].path ?? ""
                destination.allowedLevel = self.contentList[indexPath.item].contentLevel ?? 0
                destination.mainParentUuid = self.contentList[indexPath.item].contentUuid ?? ""
                if is_parent == 0{
                    destination.isEpisode = true
                }else{
                    destination.isEpisode = false
                }
                
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    destination.videoData?.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    destination.videoData?.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: destination)
            }
        } 
        
        // Single part aod
        else if (contentTypeId == 2 && is_parent == 0) && content_level == 0 {
            if template == .Phoenix {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_AUDIO_DETAILS_PAGE_VIEW_CONTROLLER) as! PhoenixAudioDetailsPageViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.name = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                viewController.fromContentPartner = true
                viewController.hidesBottomBarWhenPushed = true
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            else if template == .Raiden {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_SINGLEPART_AOD_VC) as! RaidenSinglepartAudioViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.name = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                //viewController.fromContentPartner = true
                viewController.hidesBottomBarWhenPushed = true
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.videoData?.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.videoData?.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
        } 
        
        // Multi part aod
        else if (contentTypeId == 2 && is_parent == 1) || (content_level == 0) {
            if template == .Phoenix {
                let storyboard = UIStoryboard(name: Storyboard.PHOENIX_HOME, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: Storyboard.PHOENIX_MULTIPART_AUDIO_DETAILS_VIEW_CONTROLLER) as! PhoenixMultipartAudioDetailsViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
                viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
                viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
                viewController.fromContentPartner = true
                viewController.hidesBottomBarWhenPushed = true
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            else if template == .Raiden {
                let storyboard = UIStoryboard(name: StoryboardRaiden.RAIDEN_DETAILS, bundle: Bundle.main)
                let viewController = storyboard.instantiateViewController(withIdentifier: StoryboardRaiden.RAIDEN_MULTIPART_AOD_VC) as! RaidenMultipartAudioViewController
                viewController.permalink = self.contentList[indexPath.item].contentUuid ?? ""
                viewController.contentName = self.contentList[indexPath.item].contentName ?? ""
                viewController.poster = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
                viewController.structureUuid = self.contentList[indexPath.item].structureUuid ?? ""
                viewController.contentParentUuid = self.contentList[indexPath.item].contentParentUuid ?? ""
                viewController.rootParentUuid = self.contentList[indexPath.item].rootParentUuid ?? ""
                viewController.fromContentPartner = true
                viewController.hidesBottomBarWhenPushed = true
                if let contentCreatedBy = self.contentList[indexPath.item].contentCreatedBy, contentCreatedBy != "" {
                    viewController.videoData?.contentCreatedBy = contentCreatedBy
                }
                if let userType = self.contentList[indexPath.item].userType, userType != "" {
                    viewController.videoData?.userType = userType
                }
                self.delegateDetailsPage?.gotoDetailsPage(destination: viewController)
            }
            
        } 
        
        else if (is_parent == 0 && self.contentList[indexPath.item].contentParentUuid != nil) {
            delegateDetailsPage?.handleChildContentClickForCategoryCell(content: self.contentList[indexPath.item])
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let isPortrait = CellSize.shared.checkPortrait(imageUrl: self.contentList[0].posters?.mobileApps?[0].fileUrl ?? "")
        let urlString = self.contentList[indexPath.item].posters?.mobileApps?[0].fileUrl ?? ""
           if isPortrait{
               return CellSize.shared.getPortrateCellSize()
            }else{
                return CellSize.shared.getLandscapeCellSize()
            }
        
//        if (self.contentList[0].posters?.mobileApps?[0].fileUrl == ""){
//            return CellSize.shared.getPortrateCellSize()
//        } else {
//            let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl: self.contentList[0].posters?.mobileApps?[0].fileUrl ?? "",contentPartnerAvailable:false)
//            let width = cellSize.width
//            let height = cellSize.height
//            return CGSize(width: width, height: height)
//        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
}
