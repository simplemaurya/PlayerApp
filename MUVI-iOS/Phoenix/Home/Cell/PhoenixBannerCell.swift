//
//  PhoenixBannerCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 15/09/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixBannerCell : UITableViewCell {
    
    @IBOutlet var bannerTopView: UIView!
    @IBOutlet weak var bannerImageView: AACarousel!
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var collectionViewBannerIndicator: UICollectionView!
    
    @IBOutlet weak var btnMuteUnmute: UIButton!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.bottomView.tintColor = UIColor.buttonColor()
        self.collectionViewBannerIndicator.backgroundColor = UIColor.clear
        bannerImageView.getCurrentIndex = { index in
            self.collectionViewBannerIndicator.reloadData()
        }
    }
}

extension PhoenixBannerCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bannerImageView.images.count
        
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_BANNER_INDICATOR_COLLECTION_CELL, for: indexPath) as! PhoenixBannerIndicatorCollectionCell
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

