//
//  PhoenixCastRealtedContentTableViewCell.swift
//  MUVI-iOS
//
//  Created by Muvi on 05/12/22.
//  Copyright © 2022 Muvi. All rights reserved.
//

import UIKit

class PhoenixCastRealtedContentTableViewCell: UITableViewCell {
    //MARK: - IBOutlets and Variables
    @IBOutlet weak var castRealatedContentCollectionView: UICollectionView!
    
    //Cast UUID
    var castUuid : String?
    // variable used for cast and crew array
    var CastCrewDetailsArray:[CastCrewDetailsViewModel] = [CastCrewDetailsViewModel]()
    // variable used for posterUrl string
    var posterURL:String = ""
    // variable used for postername string
    var posterName:String = ""
    // variable used for story string
    var story:String = ""
    // variable used for content type string
    var content_types_id:String = ""
    // variable used for genre string
    var genre:String = ""
    // variable used for posterUrl string
    var posterURLString:String = ""
    // variable used for name string
    var name:String = ""
    // variable used for summary string
    var summary:String = ""
    // variable used for cast_image string
    var cast_image:String = ""
    // variable used for release_date string
    var release_date:String = ""
    // Variable used for accessing Controller()
    var objectC = Controller()
    
    //It holds the current internet connection status
    var isInternetAvailable: Bool = false
    
    var controler = Muvi6ApiController()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.castRealatedContentCollectionView.delegate = self
        self.castRealatedContentCollectionView.dataSource = self
        self.castRealatedContentCollectionView.register(UINib(nibName: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, bundle: nil), forCellWithReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL)
        self.castRealatedContentCollectionView.backgroundColor = UIColor.clear
    }
}

extension PhoenixCastRealtedContentTableViewCell :  UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = self.castRealatedContentCollectionView.dequeueReusableCell(withReuseIdentifier: Storyboard.PHOENIX_SEARCH_RESULT_COLLECTIONVIEW_CELL, for: indexPath) as? PhoenixSearchResultCollectionViewCell else {
            return UICollectionViewCell()
        }
        cell.backgroundColor = UIColor.clear
        cell.clipsToBounds = true
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let numberOfItemInRow : CGFloat = (UIDevice.current.userInterfaceIdiom == .pad) ? 5 : 3
        let cellWidth : CGFloat = (self.castRealatedContentCollectionView.frame.width - CGFloat((40 + (numberOfItemInRow - 1)*20))) / numberOfItemInRow
        return CGSize(width: cellWidth , height: cellWidth * 1.653)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }
}
