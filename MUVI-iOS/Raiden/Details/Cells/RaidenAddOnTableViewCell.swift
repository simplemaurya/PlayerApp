//
//  RaidenAddOnTableViewCell.swift
//  MUVI-iOS
//
//  Created by Simple Maurya on 23/11/24.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

protocol RaidenAddOnContentDelegate: AnyObject {
    func contentClicked(addOnDetails: AddOnList?)
}

class RaidenAddOnTableViewCell: UITableViewCell , UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

  @IBOutlet weak var collectionView: UICollectionView!

  //Image Size Calculation
  var isPotrait = true
  var imageSizeWidth: CGFloat = 0.0
  var imageSizeHeight: CGFloat = 0.0
  var contentListModel =  ContentListingViewModel()
  let appD = UIApplication.shared.delegate as! AppDelegate

  var addOnList =  [AddOnList](){
      didSet{
          DispatchQueue.main.async {
              self.collectionView.delegate = self
              self.collectionView.dataSource = self
              self.collectionView.reloadData()
          }
      }
  }
  weak var addOnContentDelegate: RaidenAddOnContentDelegate?

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.clear
      self.collectionView.backgroundColor = UIColor.clear
      self.collectionView.register(UINib(nibName: StoryboardRaiden.RAIDEN_ADD_ON_COLLECTION_VIEW_CELL, bundle:nil), forCellWithReuseIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_COLLECTION_VIEW_CELL)
    }
  func numberOfSections(in collectionView: UICollectionView) -> Int {
    return 1
  }
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return addOnList.count
  }
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
      let cell: RaidenAddOnCollectionViewCell = collectionView.dequeueReusableCell(withReuseIdentifier: StoryboardRaiden.RAIDEN_ADD_ON_COLLECTION_VIEW_CELL, for: indexPath) as! RaidenAddOnCollectionViewCell
      cell.lblContentName.text = addOnList[indexPath.row].labelName
      if addOnList[indexPath.row].mediaType == 1{
          cell.addOnIcon.image = UIImage(named: "default_video")
      }else if addOnList[indexPath.row].mediaType == 2{
          cell.addOnIcon.image = UIImage(named: "default_audio")
      }else if addOnList[indexPath.row].mediaType == 3{
          cell.addOnIcon.image = UIImage(named: "default_document")
      }else if addOnList[indexPath.row].mediaType == 0{
          cell.addOnIcon.image = UIImage(named: "default_link")
      }
    return cell
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
      if self.addOnList.count > 0 {
          let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 4.5 : 2.5
          let addonCellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
          return CGSize(width: addonCellWidth, height: addonCellWidth)
      }
      return .zero
  }

  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
      self.addOnContentDelegate?.contentClicked(addOnDetails:addOnList[indexPath.row])
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
     return 16
  }
    
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
     return 16
  }

}
