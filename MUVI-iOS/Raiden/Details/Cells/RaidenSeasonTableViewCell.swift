//
//  RaidenSeasonTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 11/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenSeasonTableViewCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
  
  @IBOutlet weak var episodeCollectionView: UICollectionView!
  @IBOutlet weak var collectionViewTopConstraint: NSLayoutConstraint!

  var fromVodPlaylist: Bool?
    
  //For Child List
  weak var episodeDelegate: PhoenixMultiPartContentDelegate?

  //Current Playing ID
  var currentPlayingVideoUuid : String = ""
    let appD = UIApplication.shared.delegate as! AppDelegate
    var playlistID = ""
    
    weak var downloadDelegate: DownloadTableViewCellDelegate?
    var tableIndexPath: IndexPath! // Set from cellForRow in VC
    
  //Season Name
  var seasonName : String?{
      didSet {
        self.episodeCollectionView.reloadData()
      }
  }


  //Episode Data
  var ParentContentList: ParentContentList? {
      didSet {
          self.episodeCollectionView.reloadData()
      }
  }
    
    let multipartViewModel = MultipartViewModel()

  override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    self.backgroundColor = UIColor.clear
    self.episodeCollectionView.backgroundColor = UIColor.clear
    //Episode Collection View
    self.episodeCollectionView.delegate = self
    self.episodeCollectionView.dataSource = self
    self.episodeCollectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_EPISODE_LIST_CV_CELL, bundle:nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_EPISODE_LIST_CV_CELL)
    }

  func numberOfSections(in collectionView: UICollectionView) -> Int {
    return 1
  }

  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    if let data = self.ParentContentList?.childContent {
      let totalCount = data.count
      return min(totalCount, 5)
    } else {
      return 0
    }
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      guard let episodeCell = episodeCollectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_EPISODE_LIST_CV_CELL, for: indexPath) as? RaidenEpisodeListCollectionViewCell else {
          return UICollectionViewCell()
      }
      
      episodeCell.backgroundColor = UIColor.gray
      episodeCell.layer.cornerRadius = 5
      episodeCell.layer.masksToBounds = true
      episodeCell.clipsToBounds = true
      
      //MARK: Download
      let isFeed = self.ParentContentList?.childContent?[indexPath.item].videoDetails?.isFeed ?? true //not a live content
      let shouldShowDownload = (self.fromVodPlaylist == true && //From playlist vc
                               self.appD.isOfflineDownloadEnabled && //store offline enabled
                               isFeed == false)
      episodeCell.isHiddenDownload = !shouldShowDownload
      episodeCell.playlistUuid = (self.fromVodPlaylist == true) ? self.playlistID : ""
      episodeCell.fromPlaylistVC = (self.fromVodPlaylist == true) ? true : false
      episodeCell.childContentDetails = self.ParentContentList?.childContent?[indexPath.item]
      self.multipartViewModel.downloadButtons[self.ParentContentList?.childContent?[indexPath.row].contentUuid ?? ""] = episodeCell.downloadButton
      
      episodeCell.seasonName = self.seasonName ?? ""
      episodeCell.nowPlayingLabel.text = LanguageTranslation.shared.getLangString(key: LanguageKey.NOW_PLAYING)
      episodeCell.nowPlayingLabel.isHidden = true
      episodeCell.overlayNowPlaying.isHidden = true
    
      //Hide episode name and duration for vod playlist if poster is present, else show
      if self.fromVodPlaylist == true {
          episodeCell.seasonNameWithDuration.isHidden = true
          episodeCell.overlayGradient.isHidden = true
          episodeCell.episodeName.font = UIFont.normalText().withSize(12)
          
          if let posterUrl = self.ParentContentList?.childContent?[indexPath.row].posters?.mobileApps?[0].fileUrl {
              episodeCell.episodeName.isHidden = true
          } else {
              episodeCell.episodeName.isHidden = false
          }
      }
     
      if (GCKCastContext.sharedInstance().sessionManager.currentSession?.connectionState == GCKConnectionState.connected) && (self.ParentContentList?.childContent?[indexPath.item].contentUuid == self.currentPlayingVideoUuid) {
          episodeCell.nowPlayingLabel.isHidden = false
          episodeCell.overlayNowPlaying.isHidden = false
      }
      else if self.currentPlayingVideoUuid != "", self.ParentContentList?.childContent?[indexPath.item].contentUuid == self.currentPlayingVideoUuid && self.playlistID != "" && self.playlistID ==  self.appD.currentPlayingPlaylist {
          episodeCell.nowPlayingLabel.isHidden = false
          episodeCell.overlayNowPlaying.isHidden = false
      }
      else {
          episodeCell.nowPlayingLabel.isHidden = true
          episodeCell.overlayNowPlaying.isHidden = true
      }
      
      episodeCell.downloadDelegate = self
      
      return episodeCell
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    if let imageUrl = self.ParentContentList?.childContent?[0].posters?.mobileApps?[0].fileUrl, imageUrl != "" {
      if let cellSize = CellSize.shared.cellSizeEpisodeVideo{
          return cellSizeForEpisode(cellSize: cellSize)
      }else{
          let cellSize = MuviTemplate.shared.activeTemplate == .Raiden
          ? CellSize.shared.getLandscapeCellSize()
          : CellSize.shared.getCollectionViewDynamicCellSize(imageUrl:imageUrl)
          return cellSizeForEpisode(cellSize: cellSize)
      }
    } else {
      let cellSize = CellSize.shared.getLandscapeCellSize()
      return cellSizeForEpisode(cellSize: cellSize)
    }
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    episodeDelegate?.childClickAction(indexValue: indexPath.row, isAutoPlay: false)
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
      }else {
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 3.5 : 2.2
          let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((16 + (numberOfItemInRow - 1)*7))) / numberOfItemInRow
          return CGSize(width: cellWidth, height: cellWidth * 0.982)
      }
  }
}

//MARK: - Download
extension RaidenSeasonTableViewCell: DownloadCollectionViewCellDelegate {
    func didTapDownloadButton(in cell: UICollectionViewCell) {
        if let collectionIndexPath = self.episodeCollectionView.indexPath(for: cell) {
            downloadDelegate?.didTapDownloadInCollection(at: collectionIndexPath, inTable: tableIndexPath, inCollection: cell)
        }
    }
    
    func getdownloadProgress(in cell: UICollectionViewCell, progress: Float, content: CurrentDownloadEntityModel) {
        if self.playlistID == content.contentDetails?.contentParentUuid {
            if let collectionIndexPath = self.episodeCollectionView.indexPath(for: cell) {
                if let downloadIndex = self.ParentContentList?.childContent?.firstIndex(where: {$0.contentUuid == content.contentDetails?.movieStreamUniqueId}) {
                    let downloadIndexPath = IndexPath(row: downloadIndex, section: 0)
                    
                    DispatchQueue.main.async {
                        if let cell = self.episodeCollectionView.cellForItem(at: downloadIndexPath) as? RaidenEpisodeListCollectionViewCell {
                            cell.downloadButton.status = (progress == 1.0) ? .downloaded : .downloading
                            cell.downloadButton.setNeedsLayout()
                            cell.downloadButton.layoutIfNeeded()
                        }
                    }
                }
            }
        }
    }
}
