//
//  PhoenixSeasonDetailsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 16/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import Foundation
import UIKit
import Alamofire
import MZDownloadManager
import UserNotifications
import MediaPlayer
import Muvi6APISDK

protocol PhoenixMultiPartContentDelegate : AnyObject {
    func goToViewAllEpisodePage(episodeContentList: ParentContentList)
    func childClickAction(indexValue: Int, isAutoPlay: Bool)
}

class PhoenixSeasonDetailsTableViewCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    //MARK: - IBoutlets and Variables
    @IBOutlet weak var viewAllButton: UIButton!
    @IBOutlet weak var seasonButton: UIButton!
    @IBOutlet weak var seasonEpisodeCollectionView: UICollectionView!
    @IBOutlet weak var seasonHeaderView: UIView!
    @IBOutlet weak var seasonHeaderViewHeightConstraints: NSLayoutConstraint!
 
    //For Child List
    weak var episodeDelegate: PhoenixMultiPartContentDelegate?
    
    weak var downloadDelegate: DownloadTableViewCellDelegate?
    var tableIndexPath: IndexPath! // Set from cellForRow in VC

    var isPlayListCell : Bool = false
    var currentPlayingVideoUuid : String = ""
    var playlistID = ""
    let appD = UIApplication.shared.delegate as! AppDelegate
    var ParentContentList: ParentContentList? {
        didSet {
            self.seasonEpisodeCollectionView.reloadData()
        }
    }
    
    //Season Name
    var seasonName : String?{
        didSet {
            self.setSeasonButton()
        }
    }
    var totalEpisodeCount = 0{
        didSet {
            self.setViewAllButton()
        }
    }
    
    let multipartViewModel = MultipartViewModel()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        self.seasonEpisodeCollectionView.register(UINib(nibName: Storyboard.PHOENIX_SEASON_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_SEASON_COLLECTIONVIEW_CELL)
        self.seasonEpisodeCollectionView.backgroundColor = UIColor.clear
        self.backgroundColor = UIColor.clear
        self.seasonEpisodeCollectionView.delegate = self
        self.seasonEpisodeCollectionView.dataSource = self
        self.seasonHeaderView.backgroundColor = UIColor.clear
    }
    
    func setSeasonButton(){
//        self.seasonButton.titleLabel?.text = self.seasonName
        self.seasonButton.setTitle(self.seasonName, for: .normal)
        self.seasonButton.setTitleColor(UIColor.textColor(), for: .normal)
        self.seasonButton.titleLabel?.font = UIFont.lblBold().withSize(15) //16
        self.seasonButton.imageView?.tintColor = UIColor.textColor()
    }
    
    
    func setViewAllButton(){
       
          if !isPlayListCell {
              self.viewAllButton.setTitle("\(LanguageTranslation.shared.getLangString(key: LanguageKey.VIEW_ALL))(\(totalEpisodeCount))", for: .normal)
            self.viewAllButton.setTitleColor(UIColor.buttonColor(), for: .normal)
            self.viewAllButton.titleLabel?.font = UIFont.lblBold().withSize(15) //16po
          } else {
            //For Playlist Show the Arrow icon
            self.viewAllButton.setTitle("", for: .normal)
            let viewAllOriginalImg = UIImage(named: "Icon_viewall")
            let viewAllTintedImage = viewAllOriginalImg?.withRenderingMode(.alwaysTemplate)
            self.viewAllButton.setImage(viewAllTintedImage, for: .normal)
            self.viewAllButton.semanticContentAttribute = .forceRightToLeft
            self.viewAllButton.tintColor = UIColor.textColor()
            let padding: CGFloat = 20.0
            let imageWidth = viewAllTintedImage?.size.width ?? 0
            let buttonWidth = self.viewAllButton.bounds.width
            let leftInset = buttonWidth - imageWidth - padding
            let inset = UIEdgeInsets(top: 0, left: leftInset, bottom: 0, right: 0)
            self.viewAllButton.imageEdgeInsets = inset
            self.viewAllButton.imageView?.contentMode = .scaleAspectFill
          }
          self.viewAllButton.addTarget(self, action: #selector(self.goToViewAllPage), for: .primaryActionTriggered)
          self.viewAllButton.isHidden = (totalEpisodeCount <= 5)
    }

    //MARK: - Go To View All Episode Page
    @objc func goToViewAllPage(){
        episodeDelegate?.goToViewAllEpisodePage(episodeContentList: self.ParentContentList!)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
      if let data = self.ParentContentList?.childContent {
        let totalCount = data.count
        if data.count > 5 {
          return 5
        } else {
          return totalCount
        }
      } else {
        return 0
      }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let seasonCell = seasonEpisodeCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SEASON_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixEpisodeCollectionViewCell else {
            return UICollectionViewCell()
        }
        seasonCell.backgroundColor = UIColor.gray
        seasonCell.layer.cornerRadius = 5
        seasonCell.layer.masksToBounds = true
        seasonCell.clipsToBounds = true
        
        //MARK: Download
        let isFeed = self.ParentContentList?.childContent?[indexPath.item].videoDetails?.isFeed ?? true //not a live content
        let shouldShowDownload = (isPlayListCell == true && //From playlist vc
                                 self.appD.isOfflineDownloadEnabled && //store offline enabled
                                 isFeed == false)
        seasonCell.isHiddenDownload = !shouldShowDownload
        seasonCell.playlistUuid = (isPlayListCell == true) ? self.playlistID : ""
        seasonCell.fromPlaylistVC = (isPlayListCell == true) ? true : false
        seasonCell.childContentDetails = self.ParentContentList?.childContent?[indexPath.item]
        seasonCell.seasonName = self.seasonName ?? ""
        seasonCell.downloadDelegate = self
        self.multipartViewModel.downloadButtons[self.ParentContentList?.childContent?[indexPath.item].contentUuid ?? ""] = seasonCell.downloadButton
        
        seasonCell.nowPlayingLabel.isHidden = true
        seasonCell.nowPlayingOverlay.isHidden = true

        if isPlayListCell == true {
            if (GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected) && (self.ParentContentList?.childContent?[indexPath.item].contentUuid == self.currentPlayingVideoUuid) {
                seasonCell.nowPlayingLabel.isHidden = false
                seasonCell.nowPlayingOverlay.isHidden = false
            }
            else if self.currentPlayingVideoUuid != "", self.ParentContentList?.childContent?[indexPath.item].contentUuid == self.currentPlayingVideoUuid , self.playlistID != "" , self.playlistID ==  self.appD.currentPlayingPlaylist {
                seasonCell.nowPlayingLabel.isHidden = false
                seasonCell.nowPlayingOverlay.isHidden = false
            }
            else {
                seasonCell.nowPlayingLabel.isHidden = true
                seasonCell.nowPlayingOverlay.isHidden = true
            }
            if self.ParentContentList?.childContent?[indexPath.item].posters?.mobileApps?[0].fileUrl == "" || self.ParentContentList?.childContent?[indexPath.item].posters?.mobileApps?[0].fileUrl == nil {
                seasonCell.episodeTitleLabel.isHidden = false
            }
            else {
                seasonCell.episodeTitleLabel.isHidden = true
            }
                seasonCell.episodeDetailsLabel.isHidden = true
                seasonCell.overlayGradientImage.isHidden = true
            }
        seasonCell.freeTag.isHidden = self.ParentContentList?.childContent?[indexPath.item].isFreeContent ?? false ? false : true
        if Target.targetName == Target.ThanthiOne || Target.targetName == Target.SAPPHIRE {
            seasonCell.freeTag.isHidden = true
        }
        
        return seasonCell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        episodeDelegate?.childClickAction(indexValue: indexPath.row, isAutoPlay: false)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        if let imageUrl = self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl, imageUrl != "" {
          if isPlayListCell == true {
            if let cellSize = CellSize.shared.cellSizeEpisodeVideo {
              let width = cellSize.width
              let height = cellSize.height
              return CGSize(width: width, height: height)
            } else {
              let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:  self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl ?? "")
              let width = cellSize.width
              let height = cellSize.height
              return CGSize(width: width, height: height)
            }
          } else {
            if let cellSize = CellSize.shared.cellSizeEpisodeVideo{
                return cellSizeForEpisode(cellSize: cellSize)
            }else{
                let cellSize = CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:imageUrl)
                return cellSizeForEpisode(cellSize: cellSize)
            }
          }
        } else {
          if isPlayListCell == true {
            return CellSize.shared.getPortrateCellSize()
          } else {
            let cellSize = CellSize.shared.getPortrateCellSize()
            return cellSizeForEpisode(cellSize: cellSize)
          }
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func cellSizeForEpisode(cellSize:CGSize) -> CGSize{
        if cellSize.height > cellSize.width {
            let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 2.5
            let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*12))) / numberOfItemInRow
            return CGSize(width: cellWidth, height: cellWidth * 1.5)
        }else{
            let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 2.5 : 1.2
            let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
            return CGSize(width: cellWidth, height: cellWidth * 0.568)
        }
    }
}

//MARK: - Download
extension PhoenixSeasonDetailsTableViewCell: DownloadCollectionViewCellDelegate {
    func didTapDownloadButton(in cell: UICollectionViewCell) {
        if let collectionIndexPath = self.seasonEpisodeCollectionView.indexPath(for: cell) {
            downloadDelegate?.didTapDownloadInCollection(at: collectionIndexPath, inTable: tableIndexPath, inCollection: cell)
        }
    }
    
    func getdownloadProgress(in cell: UICollectionViewCell, progress: Float, content: CurrentDownloadEntityModel) {
        if let collectionIndexPath = self.seasonEpisodeCollectionView.indexPath(for: cell) {
            if self.playlistID == content.contentDetails?.contentParentUuid {
                if let downloadIndex = self.ParentContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}) {
                    let downloadIndexPath = IndexPath(row: downloadIndex, section: 0)
                    
                    DispatchQueue.main.async {
                        if let cell = self.seasonEpisodeCollectionView.cellForItem(at: downloadIndexPath) as? PhoenixEpisodeCollectionViewCell {
                            cell.downloadButton.status = (progress == 1.0) ? .downloaded : .downloading
                        }
                    }
                }
            }
        }
    }
}
