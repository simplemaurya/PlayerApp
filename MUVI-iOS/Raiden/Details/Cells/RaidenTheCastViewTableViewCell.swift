//
//  RaidenTheCastViewTableViewCell.swift
//  MUVI-iOS
//
//  Created by Soubhagya on 03/07/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

class RaidenTheCastViewTableViewCell: UITableViewCell, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

  @IBOutlet weak var castCollectionView: UICollectionView!

  weak var castDelegate : CastDetailsDelegate?
  var castDetails = [CastDetails](){
      didSet{
          castCollectionView.reloadData()
      }
  }
  
  override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    self.backgroundColor = UIColor.clear
    self.castCollectionView.backgroundColor = UIColor.clear
    self.castCollectionView.delegate = self
    self.castCollectionView.dataSource = self
    self.castCollectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_CAST_DETAILS_CV_CELL, bundle:nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_CAST_DETAILS_CV_CELL)
    }

  func numberOfSections(in collectionView: UICollectionView) -> Int {
    return 1
  }

  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return castDetails.count
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    let cell: RaidenCastDetailsCollectionViewCell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_CAST_DETAILS_CV_CELL, for: indexPath) as! RaidenCastDetailsCollectionViewCell

    //Add Cast Image
    if let fileUrl = self.castDetails[indexPath.item].castImageDetails?.fileUrl{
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

    if let name = self.castDetails[indexPath.item].castName{
        cell.castName.text = name
    }
    if let castTypeName = self.castDetails[indexPath.item].castTypeDetails?.castTypeName{
        cell.castDetails.text = castTypeName
    }
    cell.castImage.layer.cornerRadius = (self.getCellSize().width - 14)/2
    cell.backgroundColor = UIColor.clear
    cell.clipsToBounds = true
    return cell
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    castDelegate?.goToCastVC(castDetail: self.castDetails[indexPath.row])
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    return self.getCellSize()
  }

  func getCellSize() -> CGSize {
    let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3.5
    let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((16 + (numberOfItemInRow - 1)*8))) / numberOfItemInRow
    return CGSize(width: cellWidth, height: cellWidth * 1.25)
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
      return 16
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
      return 16
  }
}
