//
//  RaidenViewAllShimmer.swift
//  MUVI-iOS
//
//  Created by Soubhagya  on 25/10/23.
//  Copyright © 2023 Muvi. All rights reserved.
//

import UIKit

class RaidenViewAllShimmer: UIView, UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{

  @IBOutlet weak var collectionView: UICollectionView!
  @IBOutlet var mainViews: UIView!
  var forShorts = false
  /*
   // Only override draw() if you perform custom drawing.
   // An empty implementation adversely affects performance during animation.
   override func draw(_ rect: CGRect) {
   // Drawing code
   }
   */

  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    return 30
  }

  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "viewAllShimmer", for: indexPath)
    cell.backgroundColor = UIColor.gray
    cell.layer.cornerRadius = 5.0
    cell.clipsToBounds = true
    return cell
  }

  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    let cellSize = CellSize.shared.getLandscapeCellSize(forShorts: forShorts)
    let width = cellSize.width
    let height = cellSize.height
    return CGSize(width: width, height: height);
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
    return 12
  }
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
    return 10
  }

  init(frame: CGRect,fromShorts:Bool = false)
  {
      super.init(frame: frame)
      self.forShorts = fromShorts
      initialSetUp()
  }

  func initialSetUp(){
      setUpUI()

  }


  required init?(coder aDecoder: NSCoder) {
      fatalError("init(coder:) has not been implemented")
  }

  private func setUpUI(){

      Bundle.main.loadNibNamed("RaidenViewAllShimmer", owner: self, options: nil)
      addSubview(mainViews)
      mainViews.frame = self.bounds
      mainViews.autoresizingMask = [.flexibleHeight, .flexibleWidth]
      self.mainViews.backgroundColor = UIColor.appbackgroundColor()
      collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "viewAllShimmer")
  }
}
