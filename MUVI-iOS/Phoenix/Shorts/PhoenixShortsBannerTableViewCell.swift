//
//  PhoenixShortsBannerTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 25/10/26.
//  Copyright © 2026 Muvi. All rights reserved.
//

import UIKit

class PhoenixShortsBannerTableViewCell: UITableViewCell {

  @IBOutlet var bannerTopView: UIView!
  @IBOutlet weak var bannerImageView: AACarousel!
  @IBOutlet weak var bottomView: UIView!
  @IBOutlet weak var collectionViewBannerIndicator: UICollectionView!
  
  override func awakeFromNib() {
      super.awakeFromNib()
      self.bottomView.tintColor = UIColor.buttonColor()
      self.collectionViewBannerIndicator.backgroundColor = UIColor.clear
    
      collectionViewBannerIndicator.delegate = self
      collectionViewBannerIndicator.dataSource = self
      self.collectionViewBannerIndicator.register(UINib(nibName: Storyboard.PHOENIX_SHORTS_BANNER_INDICATOR_CV_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_SHORTS_BANNER_INDICATOR_CV_CELL)
    
      bannerImageView.getCurrentIndex = { index in
          self.collectionViewBannerIndicator.reloadData()
      }
  }
}

extension PhoenixShortsBannerTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
      return bannerImageView.images.count
      
  }
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SHORTS_BANNER_INDICATOR_CV_CELL, for: indexPath) as! PhoenixShortsBannerIndicatorCVCell
      if bannerImageView.currentIndex == indexPath.row{
          cell.bannerIndicatorView.backgroundColor = UIColor.buttonColor()
      }else{
          cell.bannerIndicatorView.backgroundColor = UIColor.descriptionTextColor()
      }
      return cell
  }
  
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
          collectionView.reloadData()
  }
  
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
          return CGSize(width: 10, height: 10)
  }
  
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      return 4
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      return 4
  }
}
