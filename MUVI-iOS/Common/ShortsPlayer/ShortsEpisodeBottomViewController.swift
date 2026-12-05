//
//  ShortsEpisodeBottomViewController.swift
//  MUVI-iOS
//
//  Created by Muvi on 27/09/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class ShortsEpisodeBottomViewController: UIViewController {

  @IBOutlet weak var bottomView: UIView!
  @IBOutlet weak var episodePosterImage: UIImageView!
  @IBOutlet weak var episodeTitle: UILabel!
  
  @IBOutlet weak var viewCountImageView: UIImageView!
  @IBOutlet weak var viewCountLbl: UILabel!
  
  @IBOutlet weak var closeButton: UIButton!
  
  @IBOutlet weak var segmentView: DetailSegmentView!
  
  @IBOutlet weak var episodeDescLabel: ExpandableLabel!
  
  @IBOutlet weak var episodeView: UIView!
  
  @IBOutlet weak var pageCollectionView: UICollectionView!
  
  @IBOutlet weak var episodeCollectionView: UICollectionView!
  
  @IBOutlet weak var castCollectionView: UICollectionView!
  
  var shortsPlayerViewModel : ShortsPlayerViewModel!
  
  private let episodeLoadingView: UIView = {
      let view = UIView()
      view.backgroundColor = UIColor.appbackgroundColor().withAlphaComponent(0.35)
      view.isHidden = true
      view.translatesAutoresizingMaskIntoConstraints = false
      return view
  }()
  
  private let episodeLoader: UIActivityIndicatorView = {
      let loader = UIActivityIndicatorView(style: .medium)
      loader.hidesWhenStopped = true
      loader.color = .white
      loader.translatesAutoresizingMaskIntoConstraints = false
      return loader
  }()
  
  override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        setUpLabel()
        setEpisodePoster()
        setupEpisodeLoader()
        setUpCallbacks()
    }
    
  func initialSetup(){
    segmentView.backgroundColor = .clear
    
    self.pageCollectionView.delegate = self
    self.pageCollectionView.dataSource = self
    
    self.episodeCollectionView.delegate = self
    self.episodeCollectionView.dataSource = self
    
    self.pageCollectionView.isHidden = true
    self.episodeCollectionView.isHidden = true
      
    self.castCollectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_CAST_DETAILS_CV_CELL, bundle: nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_CAST_DETAILS_CV_CELL)
    self.castCollectionView.delegate = self
    self.castCollectionView.dataSource = self
    
    viewCountImageView.tintColor = .descriptionTextColor()
    closeButton.backgroundColor = .textColor()
    closeButton.tintColor = .appbackgroundColor()
    closeButton.layer.cornerRadius = closeButton.bounds.size.width/2
    bottomView.backgroundColor = .appbackgroundColor()
    
  }
  
  func setUpLabel(){
    let contentDesc = self.shortsPlayerViewModel.playerContentList[self.shortsPlayerViewModel.selectedEpisodeIndex].contentDesc
    let hasOverview = !(contentDesc?.trimmingCharacters(in: .whitespacesAndNewlines) .isEmpty ?? true)
    
    segmentView.configure(hasOverview: hasOverview)
    
    if !hasOverview {
        showEpisodes()
    } else {
      episodeDescLabel.isHidden = false
      episodeView.isHidden = true
    }
    
    self.episodeTitle.setLabelDefaultProperty(text:self.shortsPlayerViewModel.playerContentList[self.shortsPlayerViewModel.selectedEpisodeIndex].contentName ?? "",font: UIFont.lblBold().withSize(14),textColor: UIColor.textColor(),textAlignment: .left)
    
    self.episodeDescLabel.setLabelDefaultProperty(text:contentDesc ?? "",font: UIFont.normalText().withSize(12),textColor: UIColor.textColor(),textAlignment: .left)
    
    self.viewCountLbl.setLabelDefaultProperty(text:"\(self.shortsPlayerViewModel.playerContentList[self.shortsPlayerViewModel.selectedEpisodeIndex].viewCount ?? 0)",font: UIFont.normalText().withSize(14),textColor: UIColor.descriptionTextColor(),textAlignment: .left)
    
  }
  
  func setEpisodePoster(){
    let poster = self.shortsPlayerViewModel.playerContentList[ self.shortsPlayerViewModel.selectedEpisodeIndex].posters
  
  if let fileUrl = poster?.mobileApps?.first?.fileUrl{
    if fileUrl != "" {
      episodePosterImage.kf.setImage(with: URL(string:fileUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: nil)
    } else {
      episodePosterImage.image = nil
      episodePosterImage.backgroundColor = .gray
    }
  } else {
    episodePosterImage.image = nil
    episodePosterImage.backgroundColor = .gray
  }
  }
  
  private func setupEpisodeLoader() {

      guard let superview = episodeCollectionView.superview else {
          return
      }

      superview.addSubview(episodeLoadingView)

      NSLayoutConstraint.activate([
          episodeLoadingView.leadingAnchor.constraint(
              equalTo: episodeCollectionView.leadingAnchor
          ),
          episodeLoadingView.trailingAnchor.constraint(
              equalTo: episodeCollectionView.trailingAnchor
          ),
          episodeLoadingView.topAnchor.constraint(
              equalTo: episodeCollectionView.topAnchor
          ),
          episodeLoadingView.bottomAnchor.constraint(
              equalTo: episodeCollectionView.bottomAnchor
          )
      ])

      episodeLoadingView.addSubview(episodeLoader)

      NSLayoutConstraint.activate([
          episodeLoader.centerXAnchor.constraint(
              equalTo: episodeLoadingView.centerXAnchor
          ),
          episodeLoader.centerYAnchor.constraint(
              equalTo: episodeLoadingView.centerYAnchor
          )
      ])
  }
  
  private func showEpisodeLoader() {
      episodeLoadingView.isHidden = false
      episodeLoader.startAnimating()
      episodeLoadingView.superview?.bringSubviewToFront(episodeLoadingView)
  }

  private func hideEpisodeLoader() {
      episodeLoader.stopAnimating()
      episodeLoadingView.isHidden = true
  }
  
  func setUpCallbacks(){
    segmentView.onSegmentChanged = { [weak self] segment in
            self?.segmentChanged(segment)
        }
  }
  
  private func segmentChanged(_ segment: DetailSegment) {

      switch segment {

      case .overview:
        episodeDescLabel.isHidden = false
        episodeDescLabel.addReadMoreButton()
        episodeView.isHidden = true

      case .episodes:
        self.showEpisodes()
        
      }
  }
  
  func showEpisodes(){
    episodeDescLabel.isHidden = true
    episodeDescLabel.hideReadMoreButton()
    episodeView.isHidden = false
    self.pageCollectionView.isHidden = false
    self.episodeCollectionView.isHidden = false
    self.pageCollectionView.reloadData()
    self.episodeCollectionView.reloadData()
  }
  

  @IBAction func closeButtonAction(_ sender: Any) {
    self.dismiss(animated: false)
  }
}

extension ShortsEpisodeBottomViewController : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
      if collectionView == self.pageCollectionView{
        return self.shortsPlayerViewModel.pageRanges.count
      }else if collectionView == self.episodeCollectionView{
        return self.shortsPlayerViewModel.pagedEpisodes.count
      }else{
        return self.shortsPlayerViewModel.playerContentList[ self.shortsPlayerViewModel.selectedEpisodeIndex].castDetails?.count ?? 0
      }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      if collectionView == self.pageCollectionView{
        return configPageCell(collectionView, cellForItemAt: indexPath)
      }
      else if collectionView == self.episodeCollectionView{
        return configEpisodeCell(collectionView, cellForItemAt: indexPath)
      }else{
        return configCastCell(collectionView,cellForItemAt: indexPath)
      }
      
    }
  
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      if collectionView == self.pageCollectionView{
        let itemSize = (shortsPlayerViewModel.pageRanges[indexPath.row]).size(withAttributes: [
          NSAttributedString.Key.font : UIFont.normalText()
        ])
        return CGSize(width: (itemSize.width) + 50, height: 35)
      }
        else{
          let columns: CGFloat = 6

               let spacing: CGFloat = 14

               let totalSpacing =
                   (columns - 1) * spacing

               let width =
                   (episodeCollectionView.bounds.width - totalSpacing) /
                   columns

               return CGSize(
                   width: width,
                   height: width
               )
        }
    }
  
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      if collectionView == self.pageCollectionView{
        return 5
      }else{
        return 14
      }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      if collectionView == self.pageCollectionView{
        return 5
      }else{
        return 14
      }
    }
    
    func configPageCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> ShortsEpisodePageViewCell{
      let pageRangeCell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.SHORTS_EPISODE_PAGE_VIEW_CELL, for: indexPath) as! ShortsEpisodePageViewCell
       
       pageRangeCell.backgroundColor = UIColor.clear
       pageRangeCell.clipsToBounds = true
        
       pageRangeCell.pageRangeLabel.text = self.shortsPlayerViewModel.pageRanges[indexPath.item]
      
       if self.shortsPlayerViewModel.selectedPageRange == indexPath.row{
           pageRangeCell.pageRangeLabel.textColor = UIColor.textColor()
         }else{
           pageRangeCell.pageRangeLabel.textColor = UIColor.descriptionTextColor()
         }
       return pageRangeCell
    }
  
    func configEpisodeCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> ShortsEpisodeCollectionViewCell{
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.SHORTS_EPISODE_COLLECTION_VIEW_CELL, for: indexPath) as! ShortsEpisodeCollectionViewCell
        cell.episodeLabel.layer.cornerRadius = 6
        cell.episodeLabel.layer.masksToBounds = true
        cell.episodeLabel.baselineAdjustment = .alignCenters
      
        let currentEpisode = shortsPlayerViewModel.selectedPageRange * shortsPlayerViewModel.pageSize + indexPath.item
        cell.episodeLabel.text = "\(currentEpisode+1)"
        cell.episodeLabel.textColor = UIColor.textColor()
      
          if shortsPlayerViewModel.selectedEpisodeIndex == currentEpisode{
             cell.activityIndicator.startAnimating()
             cell.episodeLabel.backgroundColor = UIColor.placeHolderColor().withAlphaComponent(0.5)
             
          }else{
            cell.activityIndicator.stopAnimating()
            cell.episodeLabel.backgroundColor = UIColor.placeHolderColor()
          }
        return cell
    }
  
  func configCastCell(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> RaidenCastDetailsCollectionViewCell{
      let cell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_CAST_DETAILS_CV_CELL, for: indexPath) as! RaidenCastDetailsCollectionViewCell
      cell.castImage.layer.cornerRadius = cell.castImage.bounds.width/2
      cell.castImage.clipsToBounds = true
    
      let castDetails = self.shortsPlayerViewModel.playerContentList[ self.shortsPlayerViewModel.selectedEpisodeIndex].castDetails
    
    if let fileUrl = castDetails?[indexPath.item].castImageDetails?.fileUrl{
      if fileUrl != "" {
        cell.castImage.kf.setImage(with: URL(string:fileUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: nil)
      } else {
        cell.castImage.image = nil
          cell.castImage.backgroundColor = .gray
      }
    } else {
      cell.castImage.image = nil
        cell.castImage.backgroundColor = .gray
    }

    if let name = castDetails?[indexPath.item].castName{
        cell.castName.text = name
    }
    if let castTypeName = castDetails?[indexPath.item].castTypeDetails?.castTypeName{
        cell.castDetails.text = castTypeName
    }
      return cell
  }
  
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.view.endEditing(true)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
      if collectionView == self.pageCollectionView{
        self.shortsPlayerViewModel.selectedPageRange = indexPath.item
        if self.shortsPlayerViewModel.pagedEpisodes.isEmpty {
          self.showEpisodeLoader()
          shortsPlayerViewModel.selectPage(
                contentUuid: shortsPlayerViewModel.navigationInput?.contentUuid ?? "",
                page: indexPath.item + 1
          ){result in
            self.hideEpisodeLoader()
            self.pageCollectionView.reloadData()
            self.episodeCollectionView.reloadData()
          }
        }else{
          self.pageCollectionView.reloadData()
          self.episodeCollectionView.reloadData()
        }
      }else{
        self.shortsPlayerViewModel.selectedEpisodeIndex = shortsPlayerViewModel.selectedPageRange * shortsPlayerViewModel.pageSize + indexPath.item
        
        print("selectedEpisode ++++\( self.shortsPlayerViewModel.selectedEpisodeIndex)")
        let contentUuid = self.shortsPlayerViewModel.playerContentList[ self.shortsPlayerViewModel.selectedEpisodeIndex].contentUuid
        self.shortsPlayerViewModel.handleEpisodeAuthorization(contentUuid ?? "", index: 0, page: 0)
        self.dismiss(animated: false)
      }
    }
    
}
