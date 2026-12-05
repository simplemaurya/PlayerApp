//
//  PhoenixCreditsTableViewCell.swift
//  MUVI-iOS
//
//  Created by Dibyajyoti on 15/11/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit
import Muvi6APISDK

protocol CastDetailsDelegate : AnyObject {
    func goToCastVC(castDetail: CastDetails)
}
class PhoenixCreditsTableViewCell: UITableViewCell, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    @IBOutlet weak var collectionView: UICollectionView!
    weak var castDelegate : CastDetailsDelegate?
    var castDetails = [CastDetails](){
        didSet{
            DispatchQueue.main.async {
                self.collectionView.reloadData()
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collectionView.register(UINib(nibName: "PhoenixCreditsCollectionViewCell", bundle:nil), forCellWithReuseIdentifier: "PhoenixCreditsCollectionViewCell")
        collectionView.delegate = self
        collectionView.dataSource = self
        
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath:IndexPath)->UICollectionViewCell
    {
        
        let cell: PhoenixCreditsCollectionViewCell = collectionView.dequeueReusableCell(withReuseIdentifier: "PhoenixCreditsCollectionViewCell", for: indexPath) as! PhoenixCreditsCollectionViewCell
        
        if indexPath.item < castDetails.count{
            if let fileUrl = self.castDetails[indexPath.item].castImageDetails?.fileUrl{
                cell.imgCredits.kf.setImage(with: URL(string:fileUrl), placeholder: UIImage(), options: nil, progressBlock: nil, completionHandler: nil)
            }
            else {
                cell.imgCredits.image =  nil
                cell.imgCredits.backgroundColor = .gray
            }
            if let name = self.castDetails[indexPath.item].castName{
                cell.lblCreditName.text = name.safeDisplay
            }
            if let castTypeName = self.castDetails[indexPath.item].castTypeDetails?.castTypeName{
                cell.lblCreditType.text = castTypeName.safeDisplay
            }
        }
        
        return cell
    }
            
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
   
        return castDetails.count
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        castDelegate?.goToCastVC(castDetail: self.castDetails[indexPath.row])
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 2.5
        let cellWidth : CGFloat = (UIScreen.main.bounds.size.width - CGFloat((40 + (numberOfItemInRow - 1)*16))) / numberOfItemInRow
        return CGSize(width: cellWidth, height: cellWidth * 1.31)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 16
    }
    
    
}
