//
//  VodMultiPartShimmer.swift
//  MUVI-iOS
//
//  Created by Muvi on 03/08/21.
//  Copyright © 2021 Muvi. All rights reserved.
//

import Foundation
class VodMultiPartShimmer: UIView,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if UIDevice.current.userInterfaceIdiom == .pad{
        return 10
        }else{
            return 6
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "viewAllShimmer", for: indexPath)

        cell.backgroundColor = UIColor.gray
        cell.layer.cornerRadius = 5.0
        cell.clipsToBounds = true
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellSize = self.getCollectionViewCellSizes(imageUrl: "")
        let width = cellSize.width
        let height = cellSize.height
        return CGSize(width: width, height: height);
       
       
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        
        return UIEdgeInsets(top: 3, left: 0, bottom: 3, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
       
        return 3
    }
    //
    func collectionView(_ collectionView: UICollectionView, layout
                            collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
       
        return 6
    }
   
    @IBOutlet var mainvodMultiPart: UIView!
    @IBOutlet weak var collectionViews: UICollectionView!
    
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        
        initialSetUp()
    }
    
    func initialSetUp(){
        setUpUI()
       
    }
    

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setUpUI(){
        Bundle.main.loadNibNamed("VodMultiPartShimmer", owner: self, options: nil)
        addSubview(mainvodMultiPart)
        mainvodMultiPart.frame = self.bounds
        mainvodMultiPart.autoresizingMask = [.flexibleHeight, .flexibleWidth]
        self.mainvodMultiPart.backgroundColor = UIColor.appbackgroundColor()
        collectionViews.backgroundColor = UIColor.clear
        collectionViews.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "viewAllShimmer")
     
    }
    /// This method is used to get the size of cells for collection view.
    ///
    /// - Parameters:
    ///   - imageUrl: Image Url for calculating the size
    ///   - numberOfColumns: (Optional) It is required to show the number of colums for vertical scrolling.
    /// - Returns: It returns the cell size
    func getCollectionViewCellSizes(imageUrl: String, _ isSeasonPage:Bool = false) -> CGSize{
        
        var portraitImageRatio: CGFloat = 10 / 7
        
       // if imageUrl == ""{
            
            var width: CGFloat = 0.0
            var height: CGFloat = 0.0
            
            if UIDevice.current.userInterfaceIdiom == .pad {
                
                let cellSpacing = CGFloat(8) //Define the space between each cell
                let leftRightMargin = CGFloat(4) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(5) //The total number of columns you want
                let totalCellSpace = cellSpacing * (numColumns - 1)
                let screenWidth = UIScreen.main.bounds.width
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                //height = 400.0 //whatever height you want
                height = (portraitImageRatio  * width )
                
            } else {
                
                let cellSpacing = CGFloat(5) //Define the space between each cell
                let leftRightMargin = CGFloat(6) //If defined in Interface Builder for "Section Insets"
                let numColumns = CGFloat(3) //The total number of columns you want
                
                let totalCellSpace = cellSpacing * (numColumns - 2)
                let screenWidth = UIScreen.main.bounds.width - 10
                width = (screenWidth - leftRightMargin - totalCellSpace) / numColumns
                
                height = (portraitImageRatio  * width )
            }
            print("Width and height ####\(width) , \(height)")
            return CGSize(width: width, height: height)
       
    }
}

